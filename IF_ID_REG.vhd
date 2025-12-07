
library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;


--NOTE:  Behaviour is that flush is sync with clk not async 
entity IF_ID_REG is 
    port(
        clk:in std_logic;
        PCchosen_in:in std_logic_vector(31 downto 0);
        SP_in:in std_logic_vector(31 downto 0);
        Instruction_in: in std_logic_vector(31 downto 0);
        IN_in:in std_logic_vector(31 downto 0);

        IF_Flush:in std_logic;
        IF_ID_Write:in std_logic;

        PCUpdated_out:out std_logic_vector(31 downto 0);
        SP_out:out std_logic_vector(31 downto 0);
        Instruction_out: out std_logic_vector(31 downto 0);
        IN_out:out std_logic_vector(31 downto 0)
    );
end entity;

architecture FDReg of IF_ID_REG is
    type storage32 is array(0 to 3) of std_logic_vector(31 downto 0);
    -- type storage1 is array(0 to 1)of std_logic;
    signal register32: storage32:= (2=>("11011000000000000000000000000000"),others=>(others=>'0'));
    -- signal register1:storage1:=(0=>'0',1=>'1');
    -- Flush is initially false and Write is initially 1

begin
    process(clk)
    begin
    if(rising_edge(clk)) then 
        if(IF_Flush='1') then
            -- INSERT NOP
            register32(2)<=("11011000000000000000000000000000");
        elsif(IF_ID_Write='1') then
            register32(2)<=Instruction_in;
            register32(0)<=PCchosen_in;
            register32(1)<=SP_in;
            register32(3)<=IN_in;
        end if; 

    end if;
    end process;
    PCUpdated_out<=register32(0);
    SP_out<=register32(1);
    Instruction_out<=register32(2);
    IN_out<=register32(3);
end architecture FDReg;

library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;
entity ID_EX_REG is 
    port(
        clk:in std_logic;
        ID_EX_Write:in std_logic;

        PCchosen_in:in std_logic_vector(31 downto 0);
        SP_in:in std_logic_vector(31 downto 0);
        IN_in:in std_logic_vector(31 downto 0);
        ReadData2: in std_logic_vector(31 downto 0);
        ReadData1: in std_logic_vector(31 downto 0);
        Immediate:in std_logic_vector(31 downto 0);
        ReadAddress1:in std_logic_vector(2 downto 0);
        Rt:in std_logic_vector (2 downto 0);
        Rd: in std_logic_vector(2 downto 0);
        FuncCode:in std_logic_vector(4 downto 0);
        -- ControlUnit Signals
        -- MEMORY
            IsRetINT:in std_logic;
            --  This seams to be the or of isRet and isINT signals
            ChooseZero:in std_logic;
            CallOrINT:in std_logic;
            AddressType:in std_logic_vector(1 downto 0);
            MemoryRead:in std_logic;
            MemoryWrite:in std_logic;
            SPDir:in std_logic;
            SPWrite:in std_logic;
            IsINT:in std_logic;
            IsRet:in std_logic;
            -- Execute
            Jump:in std_logic;
            BranchType:in std_logic_vector(1 downto 0);
            FlagRestore:in std_logic;
            INTindex :in std_logic_vector(1 downto 0);
            ALUSource:in std_logic;
            RegDst:in std_logic;
            -- ALUOP:in std_logic;
            -- DECODE 
            NeedsImmediate:in std_logic;
            RemoveFreeze:in std_logic;
            HltFreeze:in std_logic;
            -- WriteBack
            MemToReg:in std_logic_vector(1 downto 0);
            RegWrite:in std_logic;
            -- SPInc:in std_logic ;
            WriteOutput:in std_logic;
            IsSwap : in std_logic

        PCUpdated_out:out std_logic_vector(31 downto 0);
        SP_out:out std_logic_vector(31 downto 0);
        IN_out:out std_logic_vector(31 downto 0);
        ReadData2: out std_logic_vector(31 downto 0);
        ReadData1: out std_logic_vector(31 downto 0);
        Immediate:out std_logic_vector(31 downto 0);
        ReadAddress1:out std_logic_vector(2 downto 0);
        Rt:out std_logic_vector (2 downto 0);
        Rd: out std_logic_vector(2 downto 0);
        FuncCode:out std_logic_vector(4 downto 0);
 -- MEMORY
            IsRetINT:out std_logic;
            --  This seams to be the or of isRet and isINT signals
            ChooseZero:out std_logic;
            CallOrINT:out std_logic;
            AddressType:out std_logic_vector(1 downto 0);
            MemoryRead:out std_logic;
            MemoryWrite:out std_logic;
            SPDir:out std_logic;
            SPWrite:out std_logic;
            IsINT:out std_logic;
            IsRet:out std_logic;
            -- Execute
            Jump:out std_logic;
            BranchType:out std_logic_vector(1 downto 0);
            FlagRestore:out std_logic;
            INTindex :out std_logic_vector(1 downto 0);
            ALUSource:out std_logic;
            RegDst:out std_logic;
            -- ALUOP:out std_logic;
            -- DECODE 
            NeedsImmediate:out std_logic;
            RemoveFreeze:out std_logic;
            HltFreeze:out std_logic;
            -- WriteBack
            MemToReg:out std_logic_vector(1 downto 0);
            RegWrite:out std_logic;
            -- SPInc:out std_logic ;
            WriteOutput:out std_logic;
            IsSwap : out std_logic
    );
end entity;

architecture IDEXReg of ID_EX_REG is
    type storage32 is array(0 to 3) of std_logic_vector(31 downto 0);
    type storage3 is array(0 to 2)of std_logic_vector(2 downto 0);
    signal register32: storage32;
    signal register3: storage3;
    signal register5: std_logic_vector(4 downto 0);

begin
    process(clk)
    begin
    if(rising_edge(clk)) then 
        if(ID_EX_Write='1') then 
            -- all inputs writes to registers 
        end if;
    end if;
    end process;
--    Output Signals Connected to Registers

end architecture IDEXReg;


