library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity top_3ips_comb is
    port (
        clk  : in  std_logic;
        btnC : in  std_logic;
        btnL : in  std_logic;
        btnR : in  std_logic;
        sw   : in  std_logic_vector(15 downto 0);
        led  : out std_logic_vector(15 downto 0);
        seg  : out std_logic_vector(6 downto 0);
        an   : out std_logic_vector(3 downto 0);
        dp   : out std_logic
    );
end top_3ips_comb;

architecture Structural of top_3ips_comb is

    component counter
        port (
            count_m : out std_logic_vector(31 downto 0);
            count_h : out std_logic_vector(3 downto 0);
            enable  : in  std_logic;
            clk     : in  std_logic;
            rstn    : in  std_logic
        );
    end component;

    component SEVEN_SEG
        port (
            i_clk      : in  std_logic;
            i_sel      : in  std_logic_vector(3 downto 0);
            o_segments : out std_logic_vector(6 downto 0)
        );
    end component;

    component FSM
        port (
            Crystal      : in  std_logic;
            nSysReset    : in  std_logic;
            Buttons      : in  std_logic_vector(1 downto 0);
            WatchRunning : out std_logic;
            WatchReset   : out std_logic
        );
    end component;

    signal w_seg      : std_logic_vector(6 downto 0);
    signal w_watchrun : std_logic;
    signal w_watchrst : std_logic;
    signal w_cnt_h    : std_logic_vector(3 downto 0);
    signal rstn       : std_logic;
    signal w_seg_sel  : std_logic_vector(3 downto 0);
    signal w_count_m  : std_logic_vector(31 downto 0);
    signal w_buttons  : std_logic_vector(1 downto 0);

begin

    rstn      <= not btnC;
    w_buttons <= btnL & btnR;
    w_seg_sel <= sw(3 downto 0) when sw(4) = '1' else w_cnt_h;

    -- LED
    led(3 downto 0)  <= w_cnt_h;
    led(6 downto 4)  <= (others => '0');
    led(7)           <= not btnC;
    led(13 downto 8) <= (others => '0');
    led(14)          <= w_watchrst;
    led(15)          <= w_watchrun;

    -- 7-Segment
    an <= sw(15 downto 12);
    dp <= sw(11);

    seg(0) <= not w_seg(6);
    seg(1) <= not w_seg(5);
    seg(2) <= not w_seg(4);
    seg(3) <= not w_seg(3);
    seg(4) <= not w_seg(2);
    seg(5) <= not w_seg(1);
    seg(6) <= not w_seg(0);

    uCNT : counter
        port map (
            clk     => clk,
            rstn    => rstn,
            enable  => w_watchrun,
            count_m => w_count_m,
            count_h => w_cnt_h
        );

    uSEG : SEVEN_SEG
        port map (
            i_clk      => clk,
            i_sel      => w_seg_sel,
            o_segments => w_seg
        );

    uFSM : FSM
        port map (
            Crystal      => clk,
            nSysReset    => rstn,
            Buttons      => w_buttons,
            WatchRunning => w_watchrun,
            WatchReset   => w_watchrst
        );

end Structural;
