library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity counter is
    port (
        count_m : out std_logic_vector(31 downto 0);
        count_h : out std_logic_vector(3 downto 0);
        enable  : in  std_logic;
        clk     : in  std_logic;
        rstn    : in  std_logic
    );
end counter;

architecture Behavioral of counter is

    constant COUNT_MAX : unsigned(31 downto 0) := x"05F5E100"; -- for 1s

    signal count_m_i : unsigned(31 downto 0);
    signal count_h_i : unsigned(3 downto 0);

begin

    count_m <= std_logic_vector(count_m_i);
    count_h <= std_logic_vector(count_h_i);

    process (clk, rstn)
    begin
        if rstn = '0' then
            count_m_i <= (others => '0');
            count_h_i <= (others => '0');
        elsif rising_edge(clk) then
            if enable = '0' then
                count_m_i <= (others => '0');
                count_h_i <= (others => '0');
            elsif count_m_i = COUNT_MAX then
                count_m_i <= (others => '0');
                if count_h_i = 9 then -- 9s
                    count_h_i <= (others => '0');
                else
                    count_h_i <= count_h_i + 1;
                end if;
            else
                count_m_i <= count_m_i + 1;
            end if;
        end if;
    end process;

end Behavioral;
