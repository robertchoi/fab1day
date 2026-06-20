--------------------------------------------------------------------------------
--  Header
--------------------------------------------------------------------------------
--  Title       : counter_2bit (VHDL)
--  Designer    : kcmin@gonogochips.com
--  Company     :
--  Description : 2-bit synchronous counter with enable control
--  History     :
--      - <2025.03.01> Initial version (Verilog)
--      - <2025.06.01> 2'nd version
--      - <2026.01.01> 3'rd ver. - synchronizer input
--      - <2026.06.16> Converted to VHDL format
--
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

    signal div_cnt : unsigned(CNT_2_WIDTH - 1 downto 0);

    -- Enable synchronizer (disabled in current design)
    -- signal sync_d1_enable : std_logic;
    -- signal sync_d2_enable : std_logic;
    -- signal sync_enable    : std_logic;

begin

    -- Drive output high when any counter bit is set (OR reduction)
    o_div_cnt <= '0' when div_cnt = 0 else '1';

    -- Counter logic
    -- - Async active-low reset clears counter to zero
    -- - Increment on rising clock edge when enabled
    -- - Hold current value when disabled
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

    -- Enable synchronizer (disabled in current design)
    -- process (i_sys_clock, i_sys_reset_n)
    -- begin
    --     if i_sys_reset_n = '0' then
    --         sync_d1_enable <= '0';
    --         sync_d2_enable <= '0';
    --     elsif rising_edge(i_sys_clock) then
    --         sync_d1_enable <= i_en;
    --         sync_d2_enable <= sync_d1_enable;
    --     end if;
    -- end process;
    --
    -- sync_enable <= sync_d2_enable;

end Behavioral;
