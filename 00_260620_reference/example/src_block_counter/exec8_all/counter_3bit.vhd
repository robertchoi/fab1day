--------------------------------------------------------------------------------
--  Title       : counter_3bit (VHDL)
--  History     : <2026.06.16> Converted from Verilog
--------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity counter_3bit is
    port (
        i_sys_clock   : in  std_logic;
        i_sys_reset_n : in  std_logic;
        i_TM          : in  std_logic;
        i_en          : in  std_logic;
        o_div_cnt     : out std_logic;
        o_cnt_5       : out std_logic
    );
end counter_3bit;

architecture Behavioral of counter_3bit is
    constant CNT_3_WIDTH : natural := 3;
    constant CNT_5_LIMIT : unsigned(CNT_3_WIDTH - 1 downto 0) := to_unsigned(5, CNT_3_WIDTH);
    signal div_cnt       : unsigned(CNT_3_WIDTH - 1 downto 0);
    signal cnt_5         : unsigned(CNT_3_WIDTH - 1 downto 0);
begin
    o_div_cnt <= '1' when div_cnt = (CNT_3_WIDTH - 1 downto 0 => '1') else '0';
    o_cnt_5   <= '0' when cnt_5 = 0 else '1';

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

    process (i_sys_clock, i_sys_reset_n)
    begin
        if i_sys_reset_n = '0' then
            cnt_5 <= (others => '0');
        elsif rising_edge(i_sys_clock) then
            if i_en = '1' then
                if cnt_5 = CNT_5_LIMIT then
                    cnt_5 <= (others => '0');
                else
                    cnt_5 <= cnt_5 + 1;
                end if;
            else
                cnt_5 <= cnt_5;
            end if;
        end if;
    end process;
end Behavioral;
