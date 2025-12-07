library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity RegisterFile_tb is
-- Testbench entity is ALWAYS empty
end RegisterFile_tb;

architecture behavior of RegisterFile_tb is

    -- 1. COMPONENT DECLARATION
    component RegisterFile
    Port(
        clk           : in  STD_LOGIC;
        rst           : in  STD_LOGIC;
        write_enable  : in  STD_LOGIC;
        read_addr_1   : in  STD_LOGIC_VECTOR(2 downto 0);
        read_addr_2   : in  STD_LOGIC_VECTOR(2 downto 0);
        write_addr    : in  STD_LOGIC_VECTOR(2 downto 0);
        write_data    : in  STD_LOGIC_VECTOR(31 downto 0);
        read_data_1   : out STD_LOGIC_VECTOR(31 downto 0);
        read_data_2   : out STD_LOGIC_VECTOR(31 downto 0)
    );
    end component;

    -- 2. SIGNALS
    signal clk           : std_logic := '0';
    signal rst           : std_logic := '0';
    signal write_enable  : std_logic := '0';
    signal read_addr_1   : std_logic_vector(2 downto 0) := (others => '0');
    signal read_addr_2   : std_logic_vector(2 downto 0) := (others => '0');
    signal write_addr    : std_logic_vector(2 downto 0) := (others => '0');
    signal write_data    : std_logic_vector(31 downto 0) := (others => '0');
    signal read_data_1   : std_logic_vector(31 downto 0);
    signal read_data_2   : std_logic_vector(31 downto 0);

    -- Clock period
    constant clk_period : time := 10 ns;

begin

    -- 3. INSTANTIATION
    uut: RegisterFile PORT MAP (
        clk => clk,
        rst => rst,
        write_enable => write_enable,
        read_addr_1 => read_addr_1,
        read_addr_2 => read_addr_2,
        write_addr => write_addr,
        write_data => write_data,
        read_data_1 => read_data_1,
        read_data_2 => read_data_2
    );

    -- 4. CLOCK PROCESS
    clk_process :process
    begin
        clk <= '0';
        wait for clk_period/2;
        clk <= '1';
        wait for clk_period/2;
    end process;

    -- 5. STIMULUS PROCESS
    stim_proc: process
    begin
        -- A. Reset
        rst <= '1';
        wait for 20 ns;
        rst <= '0';
        wait for clk_period;

        -- B. Write to Register 1 (Synchronous Test)
        -- We set data, enable write, and wait for clock edge
        write_enable <= '1';
        write_addr <= "001"; -- Address 1
        write_data <= x"11111111"; 
        wait for clk_period; -- Wait for Rising Edge to capture

        -- C. Write to Register 2
        write_addr <= "010"; -- Address 2
        write_data <= x"22222222";
        wait for clk_period;

        -- D. Disable Write
        write_enable <= '0';
        
        -- E. Read Back (Asynchronous Test)
        -- Change address and see if data changes IMMEDIATELY (without waiting for clock)
        read_addr_1 <= "001"; -- Should see 1111...
        read_addr_2 <= "010"; -- Should see 2222...
        wait for 5 ns; -- Short wait, check waveform here! Result should be valid.

        -- F. Overwrite Test
        -- Try to overwrite Reg 1 with 3333...
        write_enable <= '1';
        write_addr <= "001";
        write_data <= x"33333333";
        wait for clk_period;

        -- Verify overwrite
        write_enable <= '0';
        read_addr_1 <= "001";
        wait for clk_period;

        wait; -- Stop
    end process;

end behavior;