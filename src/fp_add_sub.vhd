library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity fp_add_sub is
    Port ( A        : in  STD_LOGIC_VECTOR (15 downto 0);
           B        : in  STD_LOGIC_VECTOR (15 downto 0);
           sub_op   : in  STD_LOGIC;
           Result   : out STD_LOGIC_VECTOR (15 downto 0);
           is_zero  : out STD_LOGIC;
           is_inf   : out STD_LOGIC;
           is_nan   : out STD_LOGIC );
end fp_add_sub;

architecture Behavioral of fp_add_sub is
begin
    process(A, B, sub_op)
        variable sign_a, sign_b, sign_res : std_logic;
        variable exp_a, exp_b, exp_res    : integer range 0 to 63;
        variable mant_a, mant_b           : unsigned(9 downto 0);
        variable exp_diff                 : integer;
        variable sig_a_ext, sig_b_ext     : unsigned(11 downto 0);
        variable sum_sig                  : unsigned(11 downto 0);
        variable norm_mant                : unsigned(8 downto 0);
        variable nan_a, nan_b, inf_a, inf_b, zero_a, zero_b : boolean;
    begin
        sign_a := A(15);
        exp_a  := to_integer(unsigned(A(14 downto 9)));
        sign_b := B(15) xor sub_op;
        exp_b  := to_integer(unsigned(B(14 downto 9)));

        if exp_a = 0 then
            mant_a := "0" & unsigned(A(8 downto 0));
        else
            mant_a := "1" & unsigned(A(8 downto 0));
        end if;

        if exp_b = 0 then
            mant_b := "0" & unsigned(B(8 downto 0));
        else
            mant_b := "1" & unsigned(B(8 downto 0));
        end if;

        zero_a := (exp_a = 0 and A(8 downto 0) = "000000000");
        zero_b := (exp_b = 0 and B(8 downto 0) = "000000000");
        inf_a  := (exp_a = 63 and A(8 downto 0) = "000000000");
        inf_b  := (exp_b = 63 and B(8 downto 0) = "000000000");
        nan_a  := (exp_a = 63 and A(8 downto 0) /= "000000000");
        nan_b  := (exp_b = 63 and B(8 downto 0) /= "000000000");

        is_zero <= '0';
        is_inf  <= '0';
        is_nan  <= '0';

        if nan_a or nan_b then
            Result <= "0111111111111111";
            is_nan <= '1';
        elsif inf_a and inf_b and (sign_a /= sign_b) then
            Result <= "0111111111111111";
            is_nan <= '1';
        elsif inf_a then
            Result <= sign_a & "111111" & "000000000";
            is_inf <= '1';
        elsif inf_b then
            Result <= sign_b & "111111" & "000000000";
            is_inf <= '1';
        elsif zero_a and zero_b then
            Result <= (others => '0');
            is_zero <= '1';
        elsif zero_a then
            Result <= sign_b & std_logic_vector(to_unsigned(exp_b, 6)) & B(8 downto 0);
        elsif zero_b then
            Result <= sign_a & std_logic_vector(to_unsigned(exp_a, 6)) & A(8 downto 0);
        else
            sig_a_ext := "00" & mant_a;
            sig_b_ext := "00" & mant_b;

            if exp_a >= exp_b then
                exp_diff  := exp_a - exp_b;
                exp_res   := exp_a;
                sig_b_ext := shift_right(sig_b_ext, exp_diff);
            else
                exp_diff  := exp_b - exp_a;
                exp_res   := exp_b;
                sig_a_ext := shift_right(sig_a_ext, exp_diff);
            end if;

            if sign_a = sign_b then
                sum_sig  := sig_a_ext + sig_b_ext;
                sign_res := sign_a;
            else
                if sig_a_ext >= sig_b_ext then
                    sum_sig  := sig_a_ext - sig_b_ext;
                    sign_res := sign_a;
                else
                    sum_sig  := sig_b_ext - sig_a_ext;
                    sign_res := sign_b;
                end if;
            end if;

            if sum_sig = 0 then
                Result <= (others => '0');
                is_zero <= '1';
            else
                if sum_sig(11) = '1' then
                    sum_sig := shift_right(sum_sig, 1);
                    exp_res := exp_res + 1;
                else
                    for i in 0 to 10 loop
                        if sum_sig(10) = '0' and exp_res > 0 then
                            sum_sig := shift_left(sum_sig, 1);
                            exp_res := exp_res - 1;
                        end if;
                    end loop;
                end if;

                if exp_res >= 63 then
                    Result <= sign_res & "111111" & "000000000";
                    is_inf <= '1';
                elsif exp_res <= 0 then
                    Result <= (others => '0');
                    is_zero <= '1';
                else
                    norm_mant := sum_sig(9 downto 1);
                    Result <= sign_res & std_logic_vector(to_unsigned(exp_res, 6)) & std_logic_vector(norm_mant);
                end if;
            end if;
        end if;
    end process;
end Behavioral;
