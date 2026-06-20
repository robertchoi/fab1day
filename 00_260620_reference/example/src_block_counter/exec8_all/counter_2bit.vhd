--------------------------------------------------------------------------------
--  Title       : counter_2bit (VHDL)
--  History     : <2026.06.16> Converted from Verilog
--------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity counter_2bit is
    port (
        i_sys_clock   : in  std_logic;
        i_sys_reset_n : in  std_logic;
        i_TM          : in  std_logic;
        i_en          : in  std_logic;
        o_div_cnt     : out std_logic
    );
end counter_2bit;

architecture Behavioral of counter_2bit is
    constant CNT_2_WIDTH : natural := 2;
    signal div_cnt       : unsigned(CNT_2_WIDTH - 1 downto 0);
begin
    o_div_cnt <= '0' when div_cnt = 0 else '1';

    process (i_sys_clock, i_sys_reset_n)
    begin
        if i_sys_reset_n = '0' then
            div_cnt <= (others => '0');
        elsif rising_edge(i_sys_clock) then
            if i_en = '1' then
                div_cnt <= div_cnt + 1;
            else
                div_cnt <= div_cnt;
            end if;
        end if;
    end process;
end Behavioral;
