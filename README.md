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

