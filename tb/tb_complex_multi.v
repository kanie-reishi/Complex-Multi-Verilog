`timescale 1ns/1ps

module tb_complex_multi_auto;

    // 1. Parameters
    parameter WIDTH = 16;
    parameter LATENCY = 3; // Độ trễ của mạch
    parameter NUM_TESTS = 100; // Số lượng test case

    // 2. DUT Signals
    reg clk;
    reg signed [WIDTH-1:0] ar, ai;
    reg signed [WIDTH-1:0] br, bi;
    wire signed [2*WIDTH:0] pr, pi;

    // 3. Verification Variables
    integer i;
    integer err_count = 0; // Đếm số lỗi
    
    // --- HÀNG ĐỢI (QUEUE) MÔ PHỎNG ĐỘ TRỄ ---
    // Mảng này đóng vai trò như một bộ nhớ đệm
    // exp_pr_queue[0]: Kết quả mong đợi của cycle hiện tại
    // exp_pr_queue[2]: Kết quả mong đợi của 3 cycle trước (để so sánh với DUT)
    reg signed [2*WIDTH:0] exp_pr_queue [0:LATENCY-1];
    reg signed [2*WIDTH:0] exp_pi_queue [0:LATENCY-1];

    // Biến tạm để tính toán Golden Model
    reg signed [2*WIDTH:0] golden_pr_now;
    reg signed [2*WIDTH:0] golden_pi_now;

    // 4. Instantiate DUT
    complex_multi_optimized #(
        .WIDTH(WIDTH)
    ) uut (
        .clk(clk),
        .ar(ar), .ai(ai),
        .br(br), .bi(bi),
        .pr(pr), .pi(pi)
    );

    // 5. Clock Generation
    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 100MHz
    end

    // 6. Stimulus (Trình điều khiển Input)
    initial begin
        // Khởi tạo
        ar = 0; ai = 0; br = 0; bi = 0;
        err_count = 0;
        
        // Xóa sạch hàng đợi
        for (i=0; i<LATENCY; i=i+1) begin
            exp_pr_queue[i] = 0;
            exp_pi_queue[i] = 0;
        end

        // Chờ Reset ổn định (nếu có)
        #20;

        $display("---------------------------------------------------");
        $display("STARTING AUTOMATED VERIFICATION (N = %0d)", NUM_TESTS);
        $display("---------------------------------------------------");

        // Case 1: (1 + 1i) * (2 + 2i) 
        // = (1*2 - 1*2) + i(1*2 + 1*2) = 0 + 4i
        ar = 16'sd1; ai = 16'sd1;
        br = 16'sd2; bi = 16'sd2;
        @(posedge clk);
        #1; // Delay

        // Case 2: (10 + 5i) * (3 - 2i)
        // Real: 10*3 - 5*(-2) = 30 + 10 = 40
        // Imag: 10*(-2) + 5*3 = -20 + 15 = -5
        // Result: 40 - 5i
        ar = 16'sd10; ai = 16'sd5;
        br = 16'sd3; bi = -16'sd2;
        @(posedge clk);
        #1; // Delay

        // Case 3: (-5 - 5i) * (-2 - 2i)
        // Real: (-5)*(-2) - (-5)*(-2) = 10 - 10 = 0
        // Imag: (-5)*(-2) + (-5)*(-2) = 10 + 10 = 20
        // Result: 0 + 20i
        ar = -16'sd5; ai = -16'sd5;
        br = -16'sd2; bi = -16'sd2;
        @(posedge clk);
        #1; // Delay

        // Vòng lặp test ngẫu nhiên
        for (i = 0; i < NUM_TESTS; i = i + 1) begin
            @(posedge clk); 
            // Tạo input ngẫu nhiên (ép kiểu signed)
            ar = $random; ai = $random;
            br = $random; bi = $random;
            
            // Một chút delay nhỏ sau cạnh lên để tránh race condition trong mô phỏng
            #1; 
        end

        // Chờ thêm LATENCY chu kỳ nữa để check nốt các mẫu cuối cùng
        repeat(LATENCY) @(posedge clk);
        
        // Tổng kết
        $display("---------------------------------------------------");
        if (err_count == 0) begin
            $display("PASSED: All %0d test cases matched!", NUM_TESTS);
            $display("Congratulation! Your Pipeline Logic is Perfect.");
        end else begin
            $display("FAILED: Found %0d mismatches.", err_count);
        end
        $display("---------------------------------------------------");
        $finish;
    end

    // 7. Scoreboard (Bảng chấm điểm & Hàng đợi)
    // Thực hiện tại mỗi cạnh lên của Clock
    always @(posedge clk) begin
        // --- BƯỚC A: TÍNH TOÁN GOLDEN MODEL (SOFTWARE) ---
        // Tính kết quả đúng dựa trên input HIỆN TẠI
        golden_pr_now = ar*br - ai*bi;
        golden_pi_now = ar*bi + ai*br;

        // --- BƯỚC B: CẬP NHẬT HÀNG ĐỢI (SHIFT REGISTER) ---
        // Đẩy kết quả mới vào đầu, đẩy kết quả cũ xuống dưới
        // Đây chính là mô phỏng lại Pipeline của phần cứng
        exp_pr_queue[LATENCY-1] <= exp_pr_queue[LATENCY-2];
        exp_pr_queue[LATENCY-2] <= exp_pr_queue[LATENCY-3]; // (Nếu Latency=3 thì dòng này thừa, viết tổng quát)
        // ... (Với Latency = 3 thì chỉ cần 2 bước shift) ...
        
        // Viết tường minh cho Latency = 3:
        // [2] nhận của [1], [1] nhận của [0], [0] nhận giá trị mới
        exp_pr_queue[2] <= exp_pr_queue[1];
        exp_pr_queue[1] <= exp_pr_queue[0];
        exp_pr_queue[0] <= golden_pr_now;

        exp_pi_queue[2] <= exp_pi_queue[1];
        exp_pi_queue[1] <= exp_pi_queue[0];
        exp_pi_queue[0] <= golden_pi_now;

        // --- BƯỚC C: SO SÁNH (COMPARE) ---
        // Tại thời điểm này, output của DUT (pr, pi) phải khớp với
        // giá trị đã được delay 3 nhịp trong hàng đợi (tức là index cao nhất)
        
        // Chúng ta cần bỏ qua vài cycle đầu tiên khi ống chưa đầy
        if (i > LATENCY) begin 
            // So sánh DUT output với hàng đợi vị trí cuối cùng [2]
            if ((pr !== exp_pr_queue[2]) || (pi !== exp_pi_queue[2])) begin
                $display("[ERROR] Time: %0t", $time);
                $display("    Expected: Real=%d, Imag=%d", exp_pr_queue[2], exp_pi_queue[2]);
                $display("    Got     : Real=%d, Imag=%d", pr, pi);
                err_count = err_count + 1;
            end else if ( (i % 10) == 0 ) begin
                $display("[INFO] Time: %0t - Test case %0d passed.", $time, i - LATENCY + 3);
                $display("       Inputs: ar=%d, ai=%d, br=%d, bi=%d", ar, ai, br, bi);
                $display("       Expected: Real=%d, Imag=%d", exp_pr_queue[2], exp_pi_queue[2]);
                $display("       Output: Real=%d, Imag=%d", pr, pi);
                end
        end
    end

endmodule