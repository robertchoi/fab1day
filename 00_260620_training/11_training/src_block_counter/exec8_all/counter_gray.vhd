--------------------------------------------------------------------------------
--  Title       : counter_gray (VHDL)
--  History     : <2026.06.20> Converted from Verilog
--------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity counter_gray is
    port (
        i_sys_clock   : in  std_logic;
        i_sys_reset_n : in  std_logic;
        i_TM          : in  std_logic;
        i_enable      : in  std_logic;
        o_out         : out std_logic_vector(7 downto 0)
    );
end counter_gray;

architecture Behavioral of counter_gray is
    constant CNT_8_WIDTH : natural := 8;
    signal count         : unsigned(CNT_8_WIDTH - 1 downto 0);
begin
    o_out(7) <= count(7);
    o_out(6) <= count(7) xor count(6);
    o_out(5) <= count(6) xor count(5);
    o_out(4) <= count(5) xor count(4);
    o_out(3) <= count(4) xor count(3);
    o_out(2) <= count(3) xor count(2);
    o_out(1) <= count(2) xor count(1);
    o_out(0) <= count(1) xor count(0);

    process (i_sys_clock, i_sys_reset_n)
    begin
        if i_sys_reset_n = '0' then
            count <= (others => '0');
        elsif rising_edge(i_sys_clock) then
            if i_enable = '1' then
                count <= count + 1;
            else
                count <= count;
            end if;
        end if;
    end process;
end Behavioral;
