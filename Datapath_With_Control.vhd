library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Datapath_With_Control is
    Port ( 
        clk           : in  STD_LOGIC;
        rst           : in  STD_LOGIC;
        
        -- Inputs
        reg_write_en  : in  STD_LOGIC;
        OpCode        : in  STD_LOGIC_VECTOR(4 downto 0); -- NEW: 5-bit OpCode
        
        -- Addresses & Data
        r1_addr       : in  STD_LOGIC_VECTOR(2 downto 0);
        r2_addr       : in  STD_LOGIC_VECTOR(2 downto 0);
        w_addr        : in  STD_LOGIC_VECTOR(2 downto 0);
        w_data_in     : in  STD_LOGIC_VECTOR(31 downto 0);
        
        -- Outputs
        alu_result    : out STD_LOGIC_VECTOR(31 downto 0);
        alu_flags     : out STD_LOGIC_VECTOR(2 downto 0)
    );
end Datapath_With_Control;

architecture Structural of Datapath_With_Control is

    -- Components
    component RegisterFile
    Port ( 
        clk, rst, write_enable : in STD_LOGIC;
        read_addr_1, read_addr_2, write_addr : in STD_LOGIC_VECTOR(2 downto 0);
        write_data : in STD_LOGIC_VECTOR(31 downto 0);
        read_data_1, read_data_2 : out STD_LOGIC_VECTOR(31 downto 0)
    );
    end component;

    component ALU
    Port ( 
        A, B : in STD_LOGIC_VECTOR(31 downto 0);
        ALU_Sel : in STD_LOGIC_VECTOR(3 downto 0);
        Result : out STD_LOGIC_VECTOR(31 downto 0);
        Flags : out STD_LOGIC_VECTOR(2 downto 0)
    );
    end component;

    component ALU_Control
    Port (
        OpCode : in STD_LOGIC_VECTOR(4 downto 0);
        ALU_Sel : out STD_LOGIC_VECTOR(3 downto 0)
    );
    end component;

    -- Wires
    signal data_a_wire   : STD_LOGIC_VECTOR(31 downto 0);
    signal data_b_wire   : STD_LOGIC_VECTOR(31 downto 0);
    signal alu_sel_wire  : STD_LOGIC_VECTOR(3 downto 0); -- Connects Control to ALU

begin

    -- 1. Register File
    RegFile_Inst : RegisterFile PORT MAP (
        clk => clk, rst => rst, write_enable => reg_write_en,
        read_addr_1 => r1_addr, read_addr_2 => r2_addr, write_addr => w_addr,
        write_data => w_data_in,
        read_data_1 => data_a_wire,
        read_data_2 => data_b_wire
    );

    -- 2. ALU Control (The Brain)
    Control_Inst : ALU_Control PORT MAP (
        OpCode => OpCode,
        ALU_Sel => alu_sel_wire -- Output goes to internal wire
    );

    -- 3. ALU (The Calculator)
    ALU_Inst : ALU PORT MAP (
        A => data_a_wire,
        B => data_b_wire,
        ALU_Sel => alu_sel_wire, -- Input comes from wire
        Result => alu_result,
        Flags => alu_flags
    );

end Structural;
