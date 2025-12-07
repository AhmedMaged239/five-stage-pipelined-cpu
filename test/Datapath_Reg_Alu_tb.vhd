
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Datapath_Reg_Alu_tb is
-- Empty
end Datapath_Reg_Alu_tb;

architecture behavior of Datapath_Reg_Alu_tb is

    component Datapath_Reg_Alu
    Port(
        clk, rst, reg_write_en : in STD_LOGIC;
        alu_op_sel : in STD_LOGIC_VECTOR(3 downto 0);
        r1_addr, r2_addr, w_addr : in STD_LOGIC_VECTOR(2 downto 0);
        w_data_in : in STD_LOGIC_VECTOR(31 downto 0);
        alu_result : out STD_LOGIC_VECTOR(31 downto 0);
        alu_flags : out STD_LOGIC_VECTOR(2 downto 0)
    );
    end component;

    -- Signals
    signal clk, rst, reg_write_en : std_logic := '0';
    signal alu_op_sel : std_logic_vector(3 downto 0) := (others => '0');
    signal r1_addr, r2_addr, w_addr : std_logic_vector(2 downto 0) := (others => '0');
    signal w_data_in : std_logic_vector(31 downto 0) := (others => '0');
    signal alu_result : std_logic_vector(31 downto 0);
    signal alu_flags : std_logic_vector(2 downto 0);

    constant clk_period : time := 10 ns;

begin

    uut: Datapath_Reg_Alu PORT MAP (
        clk => clk, rst => rst, reg_write_en => reg_write_en,
        alu_op_sel => alu_op_sel, r1_addr => r1_addr, r2_addr => r2_addr,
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
        -- 1. Reset
        rst <= '1';
        wait for 20 ns;
        rst <= '0';
        wait for clk_period;

        -- 2. Store '5' in Register 1
        reg_write_en <= '1';
        w_addr <= "001";
        w_data_in <= std_logic_vector(to_unsigned(5, 32));
        wait for clk_period;

        -- 3. Store '3' in Register 2
        w_addr <= "010";
        w_data_in <= std_logic_vector(to_unsigned(3, 32));
        wait for clk_period;

        -- 4. Execute ADD R1, R2
        -- Disable write so we don't corrupt registers
        reg_write_en <= '0';
        
        -- Set Read Addresses
        r1_addr <= "001"; -- Read R1 (5)
        r2_addr <= "010"; -- Read R2 (3)
        
        -- Set ALU Op to ADD (0010)
        alu_op_sel <= "0010"; 
        
        -- Wait and Check Result (Expect 8)
        wait for clk_period;

        -- 5. Execute SUB R1, R2
        alu_op_sel <= "0011"; -- SUB (0011)
        -- Expect Result 2 (5 - 3)
        wait for clk_period;

        wait;
    end process;

end behavior;