--------------------------------------------------------------------------------
--  Title       : counter_onehot (VHDL)
--  History     : <2026.06.16> Converted from Verilog
--------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity counter_onehot is
    port (
        i_sys_clock   : in  std_logic;
        i_sys_reset_n : in  std_logic;
        i_TM          : in  std_logic;
        i_enable      : in  std_logic;
        o_out         : out std_logic_vector(7 downto 0)
    );
end counter_onehot;

architecture Behavioral of counter_onehot is
    constant CNT_8_WIDTH : natural := 8;
    constant ONEHOT_INIT : std_logic_vector(CNT_8_WIDTH - 1 downto 0) := "00000001";
    signal div_cnt       : std_logic_vector(CNT_8_WIDTH - 1 downto 0);
begin
    o_out <= div_cnt;

    process (i_sys_clock, i_sys_reset_n)
    begin
        if i_sys_reset_n = '0' then
            div_cnt <= ONEHOT_INIT;
        elsif rising_edge(i_sys_clock) then
            if i_enable = '1' then
                div_cnt <= div_cnt(6) & div_cnt(5) & div_cnt(4) & div_cnt(3) &
                           div_cnt(2) & div_cnt(1) & div_cnt(0) & div_cnt(7);
            else
                div_cnt <= div_cnt;
            end if;
        end if;
    end process;
end Behavioral;
