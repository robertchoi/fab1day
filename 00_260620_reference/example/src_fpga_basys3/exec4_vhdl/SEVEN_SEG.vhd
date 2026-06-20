library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity SEVEN_SEG is
    port (
        i_clk      : in  std_logic;
        i_sel      : in  std_logic_vector(3 downto 0);
        o_segments : out std_logic_vector(6 downto 0)
    );
end SEVEN_SEG;

architecture Behavioral of SEVEN_SEG is
begin

    process (i_clk)
    begin
        if rising_edge(i_clk) then
            case i_sel is
                when "0000" => o_segments <= "1111110";
                when "0001" => o_segments <= "0110000";
                when "0010" => o_segments <= "1101101";
                when "0011" => o_segments <= "1111001";
                when "0100" => o_segments <= "0110011";
                when "0101" => o_segments <= "1011011";
                when "0110" => o_segments <= "1011111";
                when "0111" => o_segments <= "1110000";
                when "1000" => o_segments <= "1111111";
                when "1001" => o_segments <= "1110011";
                when others => o_segments <= "0000001";
            end case;
        end if;
    end process;

end Behavioral;
