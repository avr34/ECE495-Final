library IEEE;
use IEEE.std_logic_1164.all;

ENTITY BCD_Decoder IS
    PORT(
        in_bits  : IN  STD_LOGIC_VECTOR(3 downto 0);
        out_bits : OUT STD_LOGIC_VECTOR(6 downto 0)
    );
END BCD_Decoder;

ARCHITECTURE behavioral OF BCD_Decoder IS
    FUNCTION seg7(digit: STD_LOGIC_VECTOR) RETURN STD_LOGIC_VECTOR IS
    BEGIN
        CASE digit IS
            WHEN "0000" => RETURN "0000001"; 
            WHEN "0001" => RETURN "1001111"; 
            WHEN "0010" => RETURN "0010010"; 
            WHEN "0011" => RETURN "0000110"; 
            WHEN "0100" => RETURN "1001100"; 
            WHEN "0101" => RETURN "0100100"; 
            WHEN "0110" => RETURN "0100000"; 
            WHEN "0111" => RETURN "0001111"; 
            WHEN "1000" => RETURN "0000000"; 
            WHEN "1001" => RETURN "0000100"; 
            WHEN "1010" => RETURN "0001000"; 
            WHEN "1011" => RETURN "1100000"; 
            WHEN "1100" => RETURN "0110001"; 
            WHEN "1101" => RETURN "1000010"; 
            WHEN "1110" => RETURN "0100111"; 
            WHEN "1111" => RETURN "0111000";
        END CASE;
    END FUNCTION;

BEGIN

    out_bits <= seg7(in_bits);

END behavioral;