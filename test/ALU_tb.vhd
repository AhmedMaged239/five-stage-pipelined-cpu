library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ALU_tb is
-- Testbench entity is ALWAYS empty
end ALU_tb;

architecture behavior of ALU_tb is

    -- 1. COMPONENT DECLARATION
    -- COPY-PASTE your Entity from Design.vhd HERE
    component ALU
    Port(
        A       : in  STD_LOGIC_VECTOR(31 downto 0);
        B       : in  STD_LOGIC_VECTOR(31 downto 0);
        ALU_Sel : in  STD_LOGIC_VECTOR(3 downto 0);
        Result  : out STD_LOGIC_VECTOR(31 downto 0);
        Flags   : out STD_LOGIC_VECTOR(2 downto 0)
    );
    end component;

    -- 2. SIGNALS (Internal wires to connect to the component)
    -- Create one signal for every Port listed above
    signal A       : std_logic_vector(31 downto 0) := (others => '0');
    signal B       : std_logic_vector(31 downto 0) := (others => '0');
    signal ALU_Sel : std_logic_vector(3 downto 0) := (others => '0');
    signal Result  : std_logic_vector(31 downto 0);
    signal Flags   : std_logic_vector(2 downto 0);

    -- Helper signals for the template structure
    signal clk     : std_logic := '0';
    
    constant clk_period : time := 10 ns; 

begin

    -- 3. INSTANTIATION (Connecting the wires)
    -- Map your Testbench Signals (left) to the Component Ports (right)
    uut: ALU PORT MAP (
        A => A,
        B => B,
        ALU_Sel => ALU_Sel,
        Result => Result,
        Flags => Flags
    );

    -- 4. CLOCK PROCESS (Do not touch this)
    -- Even though ALU is combinational, we use this for timing steps
    clk_process :process
    begin
        clk <= '0';
        wait for clk_period/2;
        clk <= '1';
        wait for clk_period/2;
    end process;

    -- 5. STIMULUS PROCESS (This is your Test Script)
    stim_proc: process
    begin
        -- Initial Wait
        wait for 20 ns;

        -- Test Case 1: MOV A (Pass A)
        -- Expect Result = 10
        ALU_Sel <= "0000";
        A <= std_logic_vector(to_unsigned(10, 32));
        B <= std_logic_vector(to_unsigned(20, 32));
        wait for clk_period;

        -- Test Case 2: MOV B (Pass B / Immediate)
        -- Expect Result = 20
        ALU_Sel <= "0001";
        wait for clk_period;

        -- Test Case 3: ADD
        -- 5 + 3 = 8
        ALU_Sel <= "0010";
        A <= std_logic_vector(to_unsigned(5, 32));
        B <= std_logic_vector(to_unsigned(3, 32));
        wait for clk_period;

        -- Test Case 4: SUB
        -- 10 - 5 = 5
        ALU_Sel <= "0011";
        A <= std_logic_vector(to_unsigned(10, 32));
        B <= std_logic_vector(to_unsigned(5, 32));
        wait for clk_period;

        -- Test Case 5: AND
        -- F0F0... AND FFFF... = F0F0...
        ALU_Sel <= "0100";
        A <= x"FFFF0000";
        B <= x"F0F0F0F0";
        wait for clk_period;

        -- Test Case 6: INC (A+1)
        -- 5 + 1 = 6
        ALU_Sel <= "0110";
        A <= std_logic_vector(to_unsigned(5, 32));
        wait for clk_period;

        -- Test Case 7: DEC (A-1)
        -- 5 - 1 = 4
        ALU_Sel <= "0111";
        wait for clk_period;

        -- Test Case 8: SETC (Force Carry)
        -- Expect Result=0, Flags(2)='1'
        ALU_Sel <= "1000";
        wait for clk_period;

        wait; -- Stop simulation
    end process;

end behavior;