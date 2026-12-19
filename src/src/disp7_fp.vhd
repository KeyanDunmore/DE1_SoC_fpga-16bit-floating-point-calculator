library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity disp7_fp is
    Port ( Hex_in   : in  STD_LOGIC_VECTOR (3 downto 0);
           Mode     : in  STD_LOGIC_VECTOR (1 downto 0);
           Char_Sel : in  INTEGER range 0 to 3;
           Dout     : out STD_LOGIC_VECTOR (6 downto 0) );
end disp7_fp;

architecture Behavioral of disp7_fp is
begin
    process(Hex_in, Mode, Char_Sel)
    begin
        if Mode = "01" then
            case Char_Sel is
                when 2 => Dout <= "1111001";
                when 1 => Dout <= "0101010";
                when 0 => Dout <= "0001110";
                when others => Dout <= "1111111";
            end case;
        elsif Mode = "10" then
            case Char_Sel is
                when 2 => Dout <= "0101010";
                when 1 => Dout <= "0001000";
                when 0 => Dout <= "0101010";
                when others => Dout <= "1111111";
            end case;
        else
            case Hex_in is
                when "0000" => Dout <= "1000000";
                when "0001" => Dout <= "1111001";
                when "0010" => Dout <= "0100100";
                when "0011" => Dout <= "0110000";
                when "0100" => Dout <= "0011001";
                when "0101" => Dout <= "0010010";
                when "0110" => Dout <= "0000010";
                when "0111" => Dout <= "1111000";
                when "1000" => Dout <= "0000000";
                when "1001" => Dout <= "0010000";
                when "1010" => Dout <= "0001000";
                when "1011" => Dout <= "0000011";
                when "1100" => Dout <= "1000110";
                when "1101" => Dout <= "0100001";
                when "1110" => Dout <= "0000110";
                when "1111" => Dout <= "0001110";
                when others => Dout <= "1111111";
            end case;
        end if;
    end process;
end Behavioral;
