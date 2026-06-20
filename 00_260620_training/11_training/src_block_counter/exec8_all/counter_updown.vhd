--------------------------------------------------------------------------------
--  Title       : counter_updown (VHDL)
--  History     : <2026.06.20> Converted from Verilog
--------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity counter_updown is
    port (
        i_sys_clock   : in  std_logic;
        i_sys_reset_n : in  std_logic;
        i_TM          : in  std_logic;
        i_updown      : in  std_logic;
        o_out         : out std_logic_vector(3 downto 0)
    );
end counter_updown;

architecture Behavioral of counter_updown is
    constant CNT_4_WIDTH : natural := 4;
    signal count         : unsigned(CNT_4_WIDTH - 1 downto 0);
    signal sync_d1_updown : std_logic;
    signal sync_d2_updown : std_logic;
    signal sync_updown    : std_logic;
begin
    o_out <= std_logic_vector(count);

    process (i_sys_clock, i_sys_reset_n)
    begin
        if i_sys_reset_n = '0' then
            sync_d1_updown <= '0';
            sync_d2_updown <= '0';
        elsif rising_edge(i_sys_clock) then
            sync_d1_updown <= i_updown;
            sync_d2_updown <= sync_d1_updown;
        end if;
    end process;

    sync_updown <= sync_d2_updown;

    process (i_sys_clock, i_sys_reset_n)
    begin
        if i_sys_reset_n = '0' then
            count <= (others => '0');
        elsif rising_edge(i_sys_clock) then
            if sync_updown = '1' then
                count <= count + 1;
            elsif sync_updown = '0' then
                count <= count - 1;
            else
                count <= (others => '0');
            end if;
        end if;
    end process;
end Behavioral;
