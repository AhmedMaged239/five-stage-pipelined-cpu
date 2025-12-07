
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Datapath_Reg_Alu is
    Port ( 
        clk           : in  STD_LOGIC;
        rst           : in  STD_LOGIC;
        
        -- Control Signals (Input from Testbench for now)
        reg_write_en  : in  STD_LOGIC;
        alu_op_sel    : in  STD_LOGIC_VECTOR(3 downto 0);
        
        -- Addresses
        r1_addr       : in  STD_LOGIC_VECTOR(2 downto 0);
        r2_addr       : in  STD_LOGIC_VECTOR(2 downto 0);
        w_addr        : in  STD_LOGIC_VECTOR(2 downto 0);
        
        -- Data Input (for writing to registers manually)
        w_data_in     : in  STD_LOGIC_VECTOR(31 downto 0);
        
        -- Outputs (to see the result)
        alu_result    : out STD_LOGIC_VECTOR(31 downto 0);
        alu_flags     : out STD_LOGIC_VECTOR(2 downto 0)
    );
end Datapath_Reg_Alu;

architecture Structural of Datapath_Reg_Alu is

    -- Component Declarations
    component RegisterFile
    Port ( 
        clk           : in  STD_LOGIC;
        rst           : in  STD_LOGIC;
        write_enable  : in  STD_LOGIC;
        
        -- Address Inputs (3 bits for 8 registers)
        read_addr_1   : in  STD_LOGIC_VECTOR(2 downto 0);
        read_addr_2   : in  STD_LOGIC_VECTOR(2 downto 0);
        write_addr    : in  STD_LOGIC_VECTOR(2 downto 0);
        
        -- Data Inputs/Outputs (32 bits)
        write_data    : in  STD_LOGIC_VECTOR(31 downto 0);
        read_data_1   : out STD_LOGIC_VECTOR(31 downto 0);
        read_data_2   : out STD_LOGIC_VECTOR(31 downto 0)
    );
    end component;

    component ALU
    Port ( 
        A       : in  STD_LOGIC_VECTOR(31 downto 0); -- Operand 1 (Register)
        B       : in  STD_LOGIC_VECTOR(31 downto 0); -- Operand 2 (Register or Immediate)
        ALU_Sel : in  STD_LOGIC_VECTOR(3 downto 0);  -- Operation Selector
        Result  : out STD_LOGIC_VECTOR(31 downto 0); -- Final Math Result
        Flags   : out STD_LOGIC_VECTOR(2 downto 0)   -- Flags: (2=C, 1=N, 0=Z)
    );
    end component;

    -- Internal Wires
    signal data_a_wire : STD_LOGIC_VECTOR(31 downto 0);
    signal data_b_wire : STD_LOGIC_VECTOR(31 downto 0);

begin

    -- 1. Instantiate Register File
    RegFile_Inst : RegisterFile PORT MAP (
        clk => clk,
        rst => rst,
        write_enable => reg_write_en,
        read_addr_1 => r1_addr,
        read_addr_2 => r2_addr,
        write_addr => w_addr,
        write_data => w_data_in,
        read_data_1 => data_a_wire, -- Output connects to...
        read_data_2 => data_b_wire  -- ...internal wires
    );

    -- 2. Instantiate ALU
    ALU_Inst : ALU PORT MAP (
        A => data_a_wire, -- ...which connect to ALU Inputs
        B => data_b_wire,
        ALU_Sel => alu_op_sel,
        Result => alu_result,
        Flags => alu_flags
    );

end Structural;