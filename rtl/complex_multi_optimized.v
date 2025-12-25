module complex_multi_optimized #(parameter WIDTH = 16)
  (input clk,
   input signed [WIDTH - 1:0] ar, ai,
   input signed [WIDTH - 1:0] br, bi,
   output reg signed [2*WIDTH:0] pr, pi);
   reg signed [WIDTH:0] s1, s2, s3;
   reg signed [WIDTH-1:0] ar_d1, ai_d1, br_d1; // d1 = delay 1 clock
  reg signed [2*WIDTH:0] k1, k2, k3;
  always @(posedge clk) begin
    // Stage 1
    s1 <= ar + ai;
    s2 <= bi - br;
    s3 <= br + bi;
    
    ai_d1 <= ai;
    ar_d1 <= ar;
    br_d1 <= br;
    // Stage 2
    k1 <= br_d1 * s1;
    k2 <= ar_d1 * s2;
    k3 <= ai_d1 * s3;
    // Stage 3
    pr <= k1 - k3;
    pi <= k1 + k2;
  end
endmodule