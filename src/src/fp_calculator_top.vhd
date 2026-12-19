library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity fp_calculator_top is
    Port ( SW   : in  STD_LOGIC_VECTOR (9 downto 0);
           KEY  : in  STD_LOGIC_VECTOR (3 downto 0);
           LEDR : out STD_LOGIC_VECTOR (9 downto 0);
           HEX0 : out STD_LOGIC_VECTOR (6 downto 0);
           HEX1 : out STD_LOGIC_VECTOR (6 downto 0);
           HEX2 : out STD_LOGIC_VECTOR (6 downto 0);
           HEX3 : out STD_LOGIC_VECTOR (6 downto 0);
           HEX4 : out STD_LOGIC_VECTOR (6 downto 0);
           HEX5 : out STD_LOGIC_VECTOR (6 downto 0) );
end fp_calculator_top;

architecture Structural of fp_calculator_top is
    signal reg_A, reg_B : STD_LOGIC_VECTOR(15 downto 0) := (others => '0');
    signal fp_result    : STD_LOGIC_VECTOR(15 downto 0);
    signal btn_a_lsb, btn_a_msb, btn_b_lsb, btn_b_msb : STD_LOGIC;
    signal flag_zero, flag_inf, flag_nan : STD_LOGIC;
    signal mode_sig : STD_LOGIC_VECTOR(1 downto 0);
begin
    btn_a_lsb <= not KEY(0);
    btn_a_msb <= not KEY(1);
    btn_b_lsb <= not KEY(2);
    btn_b_msb <= not KEY(3);

    process(btn_a_lsb) begin
        if rising_edge(btn_a_lsb) then reg_A(7 downto 0) <= SW(7 downto 0); end if;
    end process;

    process(btn_a_msb) begin
        if rising_edge(btn_a_msb) then reg_A(15 downto 8) <= SW(7 downto 0); end if;
    end process;

    process(btn_b_lsb) begin
        if rising_edge(btn_b_lsb) then reg_B(7 downto 0) <= SW(7 downto 0); end if;
    end process;

    process(btn_b_msb) begin
        if rising_edge(btn_b_msb) then reg_B(15 downto 8) <= SW(7 downto 0); end if;
    end process;

    Core: entity work.fp_add_sub
        port map( A => reg_A, B => reg_B, sub_op => SW(8), Result => fp_result,
                  is_zero => flag_zero, is_inf => flag_inf, is_nan => flag_nan );

    mode_sig <= "10" when flag_nan = '1' else
                "01" when flag_inf = '1' else
                "00";

    LEDR(0) <= flag_zero;
    LEDR(1) <= flag_inf;
    LEDR(2) <= flag_nan;
    LEDR(7 downto 3) <= (others => '0');
    LEDR(8) <= SW(8);
    LEDR(9) <= fp_result(15);

    H0: entity work.disp7_fp port map(Hex_in => fp_result(3 downto 0),   Mode => mode_sig, Char_Sel => 0, Dout => HEX0);
    H1: entity work.disp7_fp port map(Hex_in => fp_result(7 downto 4),   Mode => mode_sig, Char_Sel => 1, Dout => HEX1);
    H2: entity work.disp7_fp port map(Hex_in => fp_result(11 downto 8),  Mode => mode_sig, Char_Sel => 2, Dout => HEX2);
    H3: entity work.disp7_fp port map(Hex_in => fp_result(15 downto 12), Mode => mode_sig, Char_Sel => 3, Dout => HEX3);

    HEX5 <= "1111111";
    HEX4 <= "0111111" when SW(8) = '1' else "1111111";
end Structural;
