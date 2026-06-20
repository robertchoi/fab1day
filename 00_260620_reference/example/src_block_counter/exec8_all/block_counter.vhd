--------------------------------------------------------------------------------
--  Title       : block_counter (VHDL)
--  History     : <2026.06.16> Converted from Verilog
--------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity block_counter is
    port (
        i_sys_clock   : in  std_logic;
        i_sys_reset_n : in  std_logic;
        i_TM          : in  std_logic;
        i_enable      : in  std_logic;
        i_updown      : in  std_logic;
        o_out_2bit    : out std_logic;
        o_out_3bit    : out std_logic;
        o_out_4bit    : out std_logic;
        o_out_8bit    : out std_logic;
        o_cnt_5       : out std_logic;
        o_cnt_10      : out std_logic;
        o_cnt_100     : out std_logic;
        o_out_gray    : out std_logic_vector(7 downto 0);
        o_out_onehot  : out std_logic_vector(7 downto 0);
        o_out_ring    : out std_logic_vector(7 downto 0);
        o_out_updown  : out std_logic_vector(3 downto 0)
    );
end block_counter;

architecture Structural of block_counter is
    signal sync_reset_n : std_logic;
    signal sync_enable  : std_logic;
begin
    u_sync_sig_gen : entity work.sync_sig_gen
        port map (
            i_sys_clock    => i_sys_clock,
            i_sys_reset_n  => i_sys_reset_n,
            i_TM           => i_TM,
            i_en_in        => i_enable,
            o_sync_reset_n => sync_reset_n,
            o_sync_en      => sync_enable
        );

    u_counter_2bit : entity work.counter_2bit
        port map (
            i_sys_clock   => i_sys_clock,
            i_sys_reset_n => sync_reset_n,
            i_TM          => i_TM,
            i_en          => sync_enable,
            o_div_cnt     => o_out_2bit
        );

    u_counter_3bit : entity work.counter_3bit
        port map (
            i_sys_clock   => i_sys_clock,
            i_sys_reset_n => sync_reset_n,
            i_TM          => i_TM,
            i_en          => sync_enable,
            o_div_cnt     => o_out_3bit,
            o_cnt_5       => o_cnt_5
        );

    u_counter_4bit : entity work.counter_4bit
        port map (
            i_sys_clock   => i_sys_clock,
            i_sys_reset_n => sync_reset_n,
            i_TM          => i_TM,
            i_en          => sync_enable,
            o_div_cnt     => o_out_4bit,
            o_cnt_10      => o_cnt_10
        );

    u_counter_8bit : entity work.counter_8bit
        port map (
            i_sys_clock   => i_sys_clock,
            i_sys_reset_n => sync_reset_n,
            i_TM          => i_TM,
            i_en          => sync_enable,
            o_div_cnt     => o_out_8bit,
            o_cnt_100     => o_cnt_100
        );

    u_counter_gray : entity work.counter_gray
        port map (
            i_sys_clock   => i_sys_clock,
            i_sys_reset_n => sync_reset_n,
            i_TM          => i_TM,
            i_enable      => sync_enable,
            o_out         => o_out_gray
        );

    u_counter_onehot : entity work.counter_onehot
        port map (
            i_sys_clock   => i_sys_clock,
            i_sys_reset_n => sync_reset_n,
            i_TM          => i_TM,
            i_enable      => sync_enable,
            o_out         => o_out_onehot
        );

    u_counter_ring : entity work.counter_ring
        port map (
            i_sys_clock   => i_sys_clock,
            i_sys_reset_n => sync_reset_n,
            i_TM          => i_TM,
            i_enable      => sync_enable,
            o_out         => o_out_ring
        );

    u_counter_updown : entity work.counter_updown
        port map (
            i_sys_clock   => i_sys_clock,
            i_sys_reset_n => sync_reset_n,
            i_TM          => i_TM,
            i_updown      => i_updown,
            o_out         => o_out_updown
        );
end Structural;
