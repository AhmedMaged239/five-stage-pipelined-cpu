library ieee;
  use ieee.std_logic_1164.all;

entity debug_instruction is
  port (
    memory_data : in std_logic_vector(31 downto 0)
  );
end entity;

architecture arch of debug_instruction is
  constant ADD_OP    : std_logic_vector(4 downto 0) := "00000";
  constant SUB_OP    : std_logic_vector(4 downto 0) := "00001";
  constant AND_OP    : std_logic_vector(4 downto 0) := "00010";
  constant SWAP_OP   : std_logic_vector(4 downto 0) := "00011";
  constant NOT_OP    : std_logic_vector(4 downto 0) := "00100";
  constant MOV_OP    : std_logic_vector(4 downto 0) := "00101";
  constant INC_OP    : std_logic_vector(4 downto 0) := "00110";
  constant IADD_OP   : std_logic_vector(4 downto 0) := "00111";
  constant LDD_OP    : std_logic_vector(4 downto 0) := "01000";
  constant STD_OP    : std_logic_vector(4 downto 0) := "01001";
  constant LDM_OP    : std_logic_vector(4 downto 0) := "01010";
  constant PUSH_OP   : std_logic_vector(4 downto 0) := "01011";
  constant POP_OP    : std_logic_vector(4 downto 0) := "01100";
  constant OUT_OP    : std_logic_vector(4 downto 0) := "01101";
  constant IN_OP     : std_logic_vector(4 downto 0) := "01110";
  constant JZ_OP     : std_logic_vector(4 downto 0) := "01111";
  constant JN_OP     : std_logic_vector(4 downto 0) := "10000";
  constant JC_OP     : std_logic_vector(4 downto 0) := "10001";
  constant JMP_OP    : std_logic_vector(4 downto 0) := "10010";
  constant CALL_OP   : std_logic_vector(4 downto 0) := "10011";
  constant RTI_OP    : std_logic_vector(4 downto 0) := "10100";
  constant INT_M1_OP : std_logic_vector(4 downto 0) := "10101";
  constant INT_M2_OP : std_logic_vector(4 downto 0) := "10110";
  constant INT_M3_OP : std_logic_vector(4 downto 0) := "10111";
  constant HLT_OP    : std_logic_vector(4 downto 0) := "11000";
  constant SETC_OP   : std_logic_vector(4 downto 0) := "11001";
  constant RET_OP    : std_logic_vector(4 downto 0) := "11010";
  constant NOP_OP    : std_logic_vector(4 downto 0) := "11011";

  type instruction_type is (
      ADD_INST,
      SUB_INST,
      AND_INST,
      SWAP_INST,
      NOT_INST,
      MOV_INST,
      INC_INST,
      IADD_INST,
      LDD_INST,
      STD_INST,
      LDM_INST,
      PUSH_INST,
      POP_INST,
      OUT_INST,
      IN_INST,
      JZ_INST,
      JN_INST,
      JC_INST,
      JMP_INST,
      CALL_INST,
      RTI_INST,
      INT_M1_INST,
      INT_M2_INST,
      INT_M3_INST,
      HLT_INST,
      SETC_INST,
      RET_INST,
      NOP_INST
    );

  type register_type is (
      R0,
      R1,
      R2,
      R3,
      R4,
      R5,
      R6,
      R7
    );

  signal instruction : instruction_type := NOP_INST;
  signal reg_1       : register_type    := R0;
  signal reg_2       : register_type    := R0;
  signal reg_3       : register_type    := R0;
begin

  with memory_data(31 downto 27) select
    instruction <= ADD_INST    when ADD_OP,
                   SUB_INST    when SUB_OP,
                   AND_INST    when AND_OP,
                   SWAP_INST   when SWAP_OP,
                   NOT_INST    when NOT_OP,
                   MOV_INST    when MOV_OP,
                   INC_INST    when INC_OP,
                   IADD_INST   when IADD_OP,
                   LDD_INST    when LDD_OP,
                   STD_INST    when STD_OP,
                   LDM_INST    when LDM_OP,
                   PUSH_INST   when PUSH_OP,
                   POP_INST    when POP_OP,
                   OUT_INST    when OUT_OP,
                   IN_INST     when IN_OP,
                   JZ_INST     when JZ_OP,
                   JN_INST     when JN_OP,
                   JC_INST     when JC_OP,
                   JMP_INST    when JMP_OP,
                   CALL_INST   when CALL_OP,
                   RTI_INST    when RTI_OP,
                   INT_M1_INST when INT_M1_OP,
                   INT_M2_INST when INT_M2_OP,
                   INT_M3_INST when INT_M3_OP,
                   HLT_INST    when HLT_OP,
                   SETC_INST   when SETC_OP,
                   RET_INST    when RET_OP,
                   NOP_INST    when NOP_OP,
                   NOP_INST    when others;

  with memory_data(26 downto 24) select
    reg_1 <= R0 when "000",
             R1 when "001",
             R2 when "010",
             R3 when "011",
             R4 when "100",
             R5 when "101",
             R6 when "110",
             R7 when "111",
             R0 when others;

  with memory_data(23 downto 21) select
    reg_2 <= R0 when "000",
             R1 when "001",
             R2 when "010",
             R3 when "011",
             R4 when "100",
             R5 when "101",
             R6 when "110",
             R7 when "111",
             R0 when others;

  with memory_data(20 downto 18) select
    reg_3 <= R0 when "000",
             R1 when "001",
             R2 when "010",
             R3 when "011",
             R4 when "100",
             R5 when "101",
             R6 when "110",
             R7 when "111",
             R0 when others;
end architecture;
