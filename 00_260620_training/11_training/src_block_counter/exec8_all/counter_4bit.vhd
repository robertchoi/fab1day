--------------------------------------------------------------------------------
--  Title       : counter_4bit (VHDL)
--  History     : <2026.06.20> Converted from Verilog
--------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity counter_4bit is
    port (
        i_sys_clock   : in  std_logic;
        i_sys_reset_n : in  std_logic;
        i_TM          : in  std_logic;
        i_en          : in  std_logic;
        o_div_cnt     : out std_logic;
        o_cnt_10      : out std_logic
    );
end counter_4bit;

architecture Behavioral of counter_4bit is
    constant CNT_4_WIDTH : natural := 4;
    constant CNT_10_LIMIT : unsigned(CNT_4_WIDTH - 1 downto 0) := to_unsigned(10, CNT_4_WIDTH);
    signal div_cnt       : unsigned(CNT_4_WIDTH - 1 downto 0);
    signal cnt_10        : unsigned(CNT_4_WIDTH - 1 downto 0);
begin
    o_div_cnt <= '1' when div_cnt = (CNT_4_WIDTH - 1 downto 0 => '1') else '0';
    o_cnt_10  <= '0' when cnt_10 = 0 else '1';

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
            cnt_10 <= (others => '0');
        elsif rising_edge(i_sys_clock) then
            if i_en = '1' then
                if cnt_10 = CNT_10_LIMIT then
                    cnt_10 <= (others => '0');
                else
                    cnt_10 <= cnt_10 + 1;
                end if;
            else
                cnt_10 <= cnt_10;
            end if;
        end if;
    end process;
end Behavioral;
