--------------------------------------------------------------------------------
--  Title       : sync_sig_gen (VHDL)
--  History     : <2026.06.16> Converted from Verilog
--------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity sync_sig_gen is
    port (
        i_sys_clock   : in  std_logic;
        i_sys_reset_n : in  std_logic;
        i_TM          : in  std_logic;
        i_en_in       : in  std_logic;
        o_sync_reset_n : out std_logic;
        o_sync_en     : out std_logic
    );
end sync_sig_gen;

architecture Behavioral of sync_sig_gen is
    signal sync_d1_reset_n : std_logic;
    signal sync_d2_reset_n : std_logic;
    signal sync_d1_enable  : std_logic;
    signal sync_d2_enable  : std_logic;
    signal sync_enable     : std_logic;
begin
  o_sync_reset_n <= i_sys_reset_n when i_TM = '1' else sync_d2_reset_n;
  sync_enable    <= sync_d2_enable;
  o_sync_en      <= sync_enable;

  process (i_sys_clock, i_sys_reset_n)
  begin
    if i_sys_reset_n = '0' then
      sync_d1_reset_n <= '0';
      sync_d2_reset_n <= '0';
    elsif rising_edge(i_sys_clock) then
      sync_d1_reset_n <= '1';
      sync_d2_reset_n <= sync_d1_reset_n;
    end if;
  end process;

  process (i_sys_clock, o_sync_reset_n)
  begin
    if o_sync_reset_n = '0' then
      sync_d1_enable <= '0';
      sync_d2_enable <= '0';
    elsif rising_edge(i_sys_clock) then
      sync_d1_enable <= i_en_in;
      sync_d2_enable <= sync_d1_enable;
    end if;
  end process;
end Behavioral;
