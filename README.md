# DE1_SoC_fpga-16bit-floating-point-calculator

This project implements a 16-bit floating-point addition and subtraction calculator on a DE1-SoC learning FPGA board using VHDL. Floating-point arithmetic is fundamental and imperative to modern digital signal processing, scientific computing, and embedded systems because it displays a wide dynamic range of real numbers without sacrificing fractional precision. Unlike fixed-point adders, floating-point units must dynamically align exponents, add or subtract significands, normalize results, and handle boundary conditions that can sometimes be non numeric.
The objective of this project was to design and verify a custom 16-bit floating-point arithmetic unit. This consists of a 1-bit sign, a 6-bit excess-31 exponent, and a 9-bit mantissa, all of which are interfaced with physical switches, pushbuttons, red LEDs, and 7-segment displays. The files used as design components include a combinational arithmetic core (fp_add_sub.vhd), a multi mode 7-segment decoder (disp7_fp.vhd), and a structural top-level entity wrapper (fp_calculator_top.vhd) that latches two 16-bit operands over an 8-bit input bus. Hardware testing verified accurate normalized addition, exponent alignment, zero cancellation, negative sign handling, and special case detection for Infinity (InF) and Not a Number (NaN), confirming a successfully functional digital floating-point calculator.

Specifications 
1. Custom 16-Bit Floating-Point Format
The numerical value of a normalized 16-bit floating-point word is defined by the equation below:
	→ Value=(-1)S1+M292E-31

Bit Field 
Bit Range 
Width 
Description 
Sign (S)
[15]
1 bit
0 = Positive, 1 = Negative
Exponent (E) 
[14..9] 
6 bits 
Excess-31 biased integer (1E62 for normalized numbers) 
Mantissa (M) 
[8..0] 
9 bits 
Fractional significand with implicit leading 1 when E>0



2. Special Value Encodings
Condition 
Exponent (E) 
Mantissa (M) 
Hex Representation 
Output Behavior 
Zero 
000000 (0)
000000000 (0) 
0x0000 
Displays 0000, LEDR[0] = 1 
Infinity () 
111111 (63) 
000000000 (0) 
0x7E00 (+), 0xFE00 (-) 
Displays InF, LEDR[1] = 1 
NaN 
111111 (63) 
Non-zero 
0x7FFF 
Displays nAn, LEDR[2] = 1

# 16-Bit Floating-Point Calculator (VHDL / DE1-SoC FPGA)

![FPGA](https://img.shields.io/badge/FPGA-Intel%20Cyclone%20V%20(DE1--SoC)-blue)
![Language](https://img.shields.io/badge/Language-VHDL-orange)
![Tool](https://img.shields.io/badge/EDA-Intel%20Quartus%20Prime%20Lite-green)

A custom 16-bit floating-point addition and subtraction calculator designed in VHDL and synthesized on a **Terasic DE1-SoC FPGA (`5CSEMA5F31C6`)**. The design implements a combinational floating-point ALU with dynamic exponent alignment, sign-magnitude arithmetic, synthesizable bounded-loop normalization, IEEE-style special-case handling (`Zero`, `±Infinity`, `NaN`), and a real-time 7-segment display and LED status interface.

---

## 16-Bit Custom Floating-Point Format

Normalized values follow the equation:

$$\text{Value} = (-1)^{S} \times \left(1 + \frac{M}{2^9}\right) \times 2^{E - 31}$$

| Bit Field | Bit Range | Width | Description |
| :--- | :---: | :---: | :--- |
| **Sign ($S$)** | `[15]` | 1 bit | `0` = Positive, `1` = Negative |
| **Exponent ($E$)** | `[14..9]` | 6 bits | Excess-31 biased integer ($1 \le E \le 62$ for normalized numbers) |
| **Mantissa ($M$)** | `[8..0]` | 9 bits | Fractional significand with implicit leading `1` when $E > 0$ |

### Special Value Encodings

| Condition | Exponent ($E$) | Mantissa ($M$) | Hex Representation | Hardware Output |
| :--- | :---: | :---: | :---: | :--- |
| **Zero** | `000000` ($0$) | `000000000` ($0$) | `0x0000` | `HEX3..0` = `0000`, `LEDR[0]` = ON |
| **Infinity ($\pm\infty$)** | `111111` ($63$) | `000000000` ($0$) | `0x7E00` ($+\infty$), `0xFE00` ($-\infty$) | `HEX2..0` = `InF`, `LEDR[1]` = ON |
| **NaN** | `111111` ($63$) | Non-zero | `0x7FFF` | `HEX2..0` = `nAn`, `LEDR[2]` = ON |

---

## System Architecture

The design is partitioned into three modular VHDL files under `src/`:

1. **`fp_add_sub.vhd` (Combinational FP ALU)**
   * Unpacks 16-bit operands into sign, biased exponent, and 10-bit significand (restoring the implicit leading `1`).
   * Unifies addition and subtraction via effective sign inversion ($S_{B,\text{eff}} = S_B \oplus \text{sub\_op}$).
   * Evaluates priority special-case flags (`is_nan`, `is_inf`, `is_zero`) prior to arithmetic execution.
   * Aligns unequal exponents by right-shifting the smaller significand, executes sign-magnitude addition/subtraction, and normalizes using a synthesizable bounded `for` loop (`0 to 10`) with overflow/underflow clamping.
2. **`disp7_fp.vhd` (Multi-Mode Active-Low 7-Segment Decoder)**
   * Drives standard hexadecimal characters (`0`–`F`) in normal mode (`Mode = "00"`).
   * Switches to custom text decoding (`InF` for `Mode = "01"`, `nAn` for `Mode = "10"`) across `HEX2..0` while cleanly blanking `HEX3` (`Char_Sel => 3`).
3. **`fp_calculator_top.vhd` (Structural Top-Level Wrapper)**
   * Implements an 8-bit shared input bus (`SW[7..0]`) with four pushbutton-triggered byte latches (`KEY[3..0]`) to load two 16-bit operands (`reg_A` and `reg_B`) within the DE1-SoC's 10-switch I/O constraint.
   * Routes status flags to `LEDR` and drives `HEX5` (blank) and `HEX4` (`-` during subtraction).

---

## DE1-SoC Hardware Interface

| Board Control | Function |
| :--- | :--- |
| **`SW[7..0]`** | 8-bit data input bus (shared across lower/upper bytes) |
| **`SW[8]`** | Operation select: `0` = Add ($A + B$), `1` = Subtract ($A - B$) |
| **`KEY[0]` / `KEY[1]`** | Latch Operand A lower byte `A[7..0]` / upper byte `A[15..8]` |
| **`KEY[2]` / `KEY[3]`** | Latch Operand B lower byte `B[7..0]` / upper byte `B[15..8]` |
| **`HEX3..HEX0`** | 4-digit hexadecimal result (or `InF` / `nAn` in special modes) |
| **`HEX4` / `HEX5`** | `HEX4` displays `-` when `SW[8] = 1`; `HEX5` is always blank |
| **`LEDR[0..2]`** | Status flags: `LEDR[0]` = Zero, `LEDR[1]` = Infinity, `LEDR[2]` = NaN |
| **`LEDR[8..9]`** | `LEDR[8]` = Subtract mode active, `LEDR[9]` = Negative result sign |

---

## Hardware Verification Results

All test cases were compiled in Intel Quartus Prime Lite and verified directly on physical DE1-SoC hardware:

| Test Case | Operation | Input A (Hex) | Input B (Hex) | `SW[8]` | Expected & Observed Output | Active LEDs |
| :--- | :--- | :---: | :---: | :---: | :---: | :--- |
| **1. Basic Addition** | $1.0 + 1.0 = 2.0$ | `3E00` | `3E00` | `0` | **`4000`** | None |
| **2. Exponent Alignment** | $2.5 + 1.25 = 3.75$ | `4080` | `3E80` | `0` | **`41C0`** | None |
| **3. Zero Cancellation** | $1.25 - 1.25 = 0.0$ | `3E80` | `3E80` | `1` | **`- 0000`** | `LEDR[0]`, `LEDR[8]` |
| **4. Negative Result** | $1.25 - 2.5 = -1.25$ | `3E80` | `4080` | `1` | **`- bE80`** | `LEDR[9]`, `LEDR[8]` |
| **5a. Infinity Propagation** | $+\infty + 2.5 = +\infty$ | `7E00` | `4080` | `0` | **`InF`** | `LEDR[1]` |
| **5b. Indeterminate NaN** | $+\infty - \infty = \text{NaN}$ | `7E00` | `7E00` | `1` | **`- nAn`** | `LEDR[2]`, `LEDR[8]` |

### Board Output Gallery

| Test 1: `1.0 + 1.0 = 2.0` (`4000`) | Test 2: `2.5 + 1.25 = 3.75` (`41C0`) |
| :---: | :---: |
| ![Test 1: 4000](docs/images/test1_4000.jpg) | ![Test 2: 41C0](docs/images/test2_41C0.jpg) |

| Test 3: `1.25 - 1.25 = 0.0` (`- 0000`) | Test 4: `1.25 - 2.5 = -1.25` (`- bE80`) |
| :---: | :---: |
| ![Test 3: 0000](docs/images/test3_0000.jpg) | ![Test 4: bE80](docs/images/test4_BE80.jpg) |

| Test 5a: `∞ + 2.5 = ∞` (`InF`) | Test 5b: `∞ - ∞ = NaN` (`- nAn`) |
| :---: | :---: |
| ![Test 5a: InF](docs/images/test5a_inf.jpg) | ![Test 5b: nAn](docs/images/test5b_nan.jpg) |

---

## Repository Structure

```text
fpga-16bit-floating-point-calculator/
├── src/
│   ├── fp_add_sub.vhd           # 16-bit combinational floating-point ALU
│   ├── disp7_fp.vhd             # Multi-mode active-low 7-segment decoder
│   └── fp_calculator_top.vhd    # Top-level DE1-SoC wrapper & byte latches
├── constraints/
│   └── 316FinalProject.qsf      # Verified DE1-SoC pin assignments
├── docs/
│   ├── images/                  # Hardware verification board photos
│   └── ECE316_Final_Report.pdf  # Complete lab report & design synthesis
└── README.md
