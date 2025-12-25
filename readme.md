# Complex Multiplier Using Gauss Algorithm – Verilog Project

## 📌 Overview

This project implements a **complex number multiplier** in **Verilog HDL**, optimized using the **Gauss multiplication algorithm**. Instead of the conventional 4 real multipliers, this design uses **only 3 real multipliers**, reducing hardware resource usage while maintaining correct functionality.

The design is organized as a **3-stage pipeline**, making it suitable for high-throughput digital signal processing (DSP) and hardware acceleration applications.

For two complex numbers:
[
(a + jb) \times (c + jd)
]

The Gauss algorithm computes:
[
\begin{aligned}
P_1 &= a \times c \
P_2 &= b \times d \
P_3 &= (a + b) \times (c + d) \
\
\text{Real} &= P_1 - P_2 \
\text{Imag} &= P_3 - P_1 - P_2
\end{aligned}
]

➡️ This reduces the number of multipliers from **4 to 3**, at the cost of additional adders and subtractors.

---

## 🏗️ Architecture

### 🔹 Gauss-Based 3-Stage Pipeline (Implementation Details)

This design uses a **rearranged Gauss multiplication form** tailored for pipelined hardware. The complex inputs are:

* Input A = ar + j·ai
* Input B = br + j·bi

Instead of directly computing (ac, bd, ad, bc), the design forms intermediate sums and reuses them across stages to minimize multipliers.

---

### 🧩 Stage 1 – Pre-computation (Add/Sub Operations)

In the first pipeline stage, only adders/subtractors are used:

* s1 = ar + ai
* s2 = br − bi
* s3 = br + bi

These intermediate results are registered and forwarded to the next stage. In parallel, the original values of **ar**, **ai**, and **br** are delayed using pipeline registers for proper alignment.

---

### 🧩 Stage 2 – Multiplication Stage (3 Real Multipliers)

The second stage performs **exactly three real multiplications**:

* k1 = br_d1 × s1
* k2 = ar_d1 × s2
* k3 = ai_d1 × s3

Where:

* `ar_d1`, `ai_d1`, and `br_d1` are one-cycle delayed versions of the original inputs
* `s1`, `s2`, `s3` are the registered sums from Stage 1

This stage is the computational core and represents the optimized Gauss formulation with reduced multiplier count.

---

### 🧩 Stage 3 – Final Combination

In the final pipeline stage, the real and imaginary parts are reconstructed using add/subtract operations:

* pr (real part) = k1 − k3
* pi (imaginary part) = k1 + k2

The results are registered to produce the final complex output, aligned with the pipeline latency.

---

This organization achieves **one complex multiplication per clock cycle** after pipeline fill, while using only **3 real multipliers**.

## 📂 Project Structure

```
Complex_Multi_Verilog/
├── rtl/
│   └── complex_multiplier_gauss.v   # Complex multiplier using Gauss algorithm
│
├── tb/
│   └── tb_complex_multiplier.v      # Testbench with FIFO-based verification
│
│
└── README.md
```

---

## 🧪 Testbench & Verification

### 🔹 Verification Methodology

The testbench is designed for **self-checking verification**:

* A **FIFO** is used to store golden reference results
* FIFO depth compensates for the **3-cycle pipeline latency**
* DUT outputs are automatically compared against FIFO outputs
* Any mismatch is reported as an error

---

### 🔹 Test Cases

The verification includes:

* ✅ **3 predefined test cases**

  * Simple and corner-case values
  * Useful for debugging and waveform inspection

* 🎲 **100 random test cases**

  * Randomized real and imaginary inputs
  * Stress-test for correctness and pipeline stability

➡️ All test cases pass successfully in simulation.

---

## ⏱️ Performance Characteristics

* **Algorithm**: Gauss complex multiplication
* **Real multipliers used**: 3 (instead of 4)
* **Pipeline stages**: 3
* **Latency**: 3 clock cycles
* **Throughput**: 1 complex result per clock cycle (after pipeline fill)

---

## 🛠️ Tools & Environment

* **Language**: Verilog HDL
* **Design level**: RTL, fully synchronous
* **Simulation**: ModelSim / QuestaSim (or equivalent)

---

## 🚀 How to Run Simulation (Example: ModelSim)

```tcl
vlog rtl/complex_multiplier_gauss.v
vlog tb/tb_complex_multiplier.v
vsim tb_complex_multiplier
run -all
```

---

## 📈 Possible Extensions

* Parameterized bit-width for real and imaginary parts
* Add `valid` / `ready` handshake signals
* Extend to **complex MAC** or FFT processing blocks
* Synthesis and FPGA resource utilization analysis

---

## 👤 Author

* Designed and verified by **Chi Cong**
* Educational project focused on **Digital IC Design, Verilog, and Pipeline Optimization**

---

✨ *This project demonstrates algorithm-level optimization (Gauss method) combined with pipeline architecture for efficient complex arithmetic hardware.*
