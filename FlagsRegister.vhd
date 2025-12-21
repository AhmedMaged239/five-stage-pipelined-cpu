library IEEE;
  use IEEE.STD_LOGIC_1164.all;
  use IEEE.NUMERIC_STD.all;

entity FlagsRegister is
  port (
    clk                : in  std_logic;
    EX_MEM_IsRTI       : in  std_logic;
    opcode             : in  std_logic_vector(4 downto 0);
    ID_EX_Branch_Taken : in  std_logic;
    alu_sel            : in  std_logic_vector(3 downto 0);
    alu_result         : in  std_logic_vector(32 downto 0);
    modify_flags       : in  std_logic;
    memory_flags       : in  std_logic_vector(2 downto 0);
    flags              : out std_logic_vector(2 downto 0)
  );
end entity;

architecture arch of FlagsRegister is
  signal zero_flag     : std_logic := '0';
  signal negative_flag : std_logic := '0';
  signal carry_flag    : std_logic := '0';

  -- Opcode constants
  constant JZ_OP : std_logic_vector(4 downto 0) := "01111";
  constant JN_OP : std_logic_vector(4 downto 0) := "10000";
  constant JC_OP : std_logic_vector(4 downto 0) := "10001";
begin

  process (clk, EX_MEM_IsRTI)
  begin
    if (EX_MEM_IsRTI = '1') then
      zero_flag <= memory_flags(0);
      negative_flag <= memory_flags(1);
      carry_flag <= memory_flags(2);
    elsif (rising_edge(clk)) then
      if (modify_flags = '1') then
        -- Drive Flags
        -- Zero Flag (Z): 1 if result is zero
        if (alu_result(31 downto 0) = x"00000000") then
          zero_flag <= '1';
        else
          zero_flag <= '0';
        end if;

        -- Negative Flag (N): 1 if MSB (bit 31) is 1
        negative_flag <= alu_result(31);

        -- Carry Flag (C): 
        -- If Op is SETC ("1000"), force 1. 
        -- Otherwise, take the 33rd bit (index 32).
        if (alu_sel = "1000") then
          carry_flag <= '1';
        else
          carry_flag <= alu_result(32);
        end if;

      elsif (ID_EX_Branch_Taken = '1') then
        if (opcode = JZ_OP)
        then
          zero_flag <= '0';
        end if;

        if (opcode = JN_OP)
        then
          negative_flag <= '0';
        end if;

        if (opcode = JC_OP)
        then
          carry_flag <= '0';
        end if;
      end if;
    end if;
  end process;

  flags <= carry_flag & negative_flag & zero_flag;
end architecture;
