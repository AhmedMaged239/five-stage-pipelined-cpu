library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Datapath_With_Control_tb is
-- Empty
end Datapath_With_Control_tb;

architecture behavior of Datapath_With_Control_tb is

    component Datapath_With_Control
    Port(
        clk, rst, reg_write_en : in STD_LOGIC;
        OpCode : in STD_LOGIC_VECTOR(4 downto 0);
        r1_addr, r2_addr, w_addr : in STD_LOGIC_VECTOR(2 downto 0);
        w_data_in : in STD_LOGIC_VECTOR(31 downto 0);
        alu_result : out STD_LOGIC_VECTOR(31 downto 0);
        alu_flags : out STD_LOGIC_VECTOR(2 downto 0)
    );
    end component;

    -- Signals
    signal clk, rst, reg_write_en : std_logic := '0';
    signal OpCode : std_logic_vector(4 downto 0) := (others => '0');
    signal r1_addr, r2_addr, w_addr : std_logic_vector(2 downto 0) := (others => '0');
    signal w_data_in : std_logic_vector(31 downto 0) := (others => '0');
    signal alu_result : std_logic_vector(31 downto 0);
    signal alu_flags : std_logic_vector(2 downto 0);

    constant clk_period : time := 10 ns;

begin

    uut: Datapath_With_Control PORT MAP (
        clk => clk, rst => rst, reg_write_en => reg_write_en,
        OpCode => OpCode, r1_addr => r1_addr, r2_addr => r2_addr,
        w_addr => w_addr, w_data_in => w_data_in,
        alu_result => alu_result, alu_flags => alu_flags
    );

    clk_process :process
    begin
        clk <= '0'; wait for clk_period/2;
        clk <= '1'; wait for clk_period/2;
    end process;

    stim_proc: process
    begin
        rst <= '1'; wait for 20 ns; rst <= '0'; wait for clk_period;

        -- 1. Setup Registers: R1=10, R2=20
        reg_write_en <= '1';
        w_addr <= "001"; w_data_in <= std_logic_vector(to_unsigned(10, 32)); wait for clk_period;
        w_addr <= "010"; w_data_in <= std_logic_vector(to_unsigned(20, 32)); wait for clk_period;
        reg_write_en <= '0';

        -- 2. Test ADD Instruction (OpCode 00000)
        -- Logic: ADD R?, R1, R2 -> Expect 10 + 20 = 30
        r1_addr <= "001"; r2_addr <= "010";
        OpCode <= "00000"; -- ADD
        wait for clk_period;

        -- 3. Test SUB Instruction (OpCode 00001)
        -- Logic: SUB R?, R2, R1 -> Expect 20 - 10 = 10
        -- Note: Architecture reads R1 as A, R2 as B. So this is 10 - 20 = -10 (FFFFFFF6)
        OpCode <= "00001"; -- SUB
        wait for clk_period;

        -- 4. Test SETC (OpCode 11001)
        -- Expect Flags(2) = '1'
        OpCode <= "11001";
        wait for clk_period;

        wait;
    end process;

end behavior;
