-- ------------- Watch Controller -------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity FSM is
    port (
        Crystal      : in  std_logic;
        nSysReset    : in  std_logic;
        Buttons      : in  std_logic_vector(1 downto 0);
        WatchRunning : out std_logic;
        WatchReset   : out std_logic
    );
end FSM;

architecture Behavioral of FSM is

    constant Zero     : std_logic_vector(2 downto 0) := "000";
    constant Start    : std_logic_vector(2 downto 0) := "001";
    constant Running  : std_logic_vector(2 downto 0) := "010";
    constant Stop     : std_logic_vector(2 downto 0) := "011";
    constant Stopped  : std_logic_vector(2 downto 0) := "100";
    constant Reset_st : std_logic_vector(2 downto 0) := "101";

    signal State    : std_logic_vector(2 downto 0);
    signal nxtState : std_logic_vector(2 downto 0);

begin

    seq_proc : process (Crystal, nSysReset)
    begin
        if nSysReset = '0' then
            State <= Zero;
        elsif rising_edge(Crystal) then
            State <= nxtState;
        end if;
    end process seq_proc;

    comb_proc : process (State, Buttons)
    begin
        WatchRunning <= '0';
        WatchReset   <= '0';
        nxtState     <= State;

        case State is
            when Zero =>
                if Buttons(1) = '1' then
                    nxtState <= Start;
                end if;

            when Start =>
                WatchRunning <= '1';
                if Buttons = "00" then
                    nxtState <= Running;
                end if;

            when Running =>
                WatchRunning <= '1';
                if Buttons(1) = '1' then
                    nxtState <= Stop;
                end if;

            when Stop =>
                if Buttons = "00" then
                    nxtState <= Stopped;
                end if;

            when Stopped =>
                if Buttons(1) = '1' then
                    nxtState <= Start;
                elsif Buttons(0) = '1' then
                    nxtState <= Reset_st;
                end if;

            when Reset_st =>
                WatchReset <= '1';
                if Buttons = "00" then
                    nxtState <= Zero;
                end if;

            when others =>
                nxtState <= (others => 'X');
        end case;
    end process comb_proc;

end Behavioral;
