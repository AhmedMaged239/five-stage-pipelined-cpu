library ieee;
  use ieee.std_logic_1164.all;
  use ieee.numeric_std.all;

entity cpu is
  port (
    clk : std_logic
  );
end entity;

architecture arch of cpu is
  -- ============================== Signals ==============================
  -- Control unit signals
  signal IsRetINT       : std_logic;
  signal ChooseZero     : std_logic;
  signal CallOrINT      : std_logic;
  signal AddressType    : std_logic_vector(1 downto 0);
  signal MemoryRead     : std_logic;
  signal MemoryWrite    : std_logic;
  signal SPDir          : std_logic;
  signal Jump           : std_logic;
  signal BranchType     : std_logic_vector(1 downto 0);
  signal FlagRestore    : std_logic;
  signal INTindex       : std_logic_vector(1 downto 0);
  signal ALUSource      : std_logic;
  signal RegDst         : std_logic;
  signal NeedsImmediate : std_logic;
  signal RemoveFreeze   : std_logic;
  signal HltFreeze      : std_logic;
  signal MemToReg       : std_logic_vector(1 downto 0);
  signal RegWrite       : std_logic;
  signal WriteOutput    : std_logic;
  signal IsSwap         : std_logic;
  signal SPWrite        : std_logic;
  signal IsINT          : std_logic;
  signal IsRet          : std_logic;
  -- Fetch stage signals
  signal pc_inc, pc_out : std_logic_vector(31 downto 0);
  signal memory_data    : std_logic_vector(31 downto 0);
  -- Decode Stage signals
  signal rs, rt : std_logic_vector(31 downto 0);
  -- Execute Stage signals
  signal alu_result : std_logic_vector(31 downto 0);
  signal alu_flags  : std_logic_vector(2 downto 0);
  signal alu_sel    : std_logic_vector(3 downto 0);
begin
  -- ============================== Fetch Stage ==============================
  pc_inc <= std_logic_vector(unsigned(pc_out) + 1);

  pc_inst: entity work.PC
    generic map (
      WIDTH => 32
    )
    port map (
      clock        => clk,
      reset        => '0',
      write_enable => '1',
      write_data   => pc_inc,
      pc_value     => pc_out
    );

  id_memory_inst: entity work.ID_Memory
    generic map (
      ADDR_WIDTH => 18,
      DATA_WIDTH => 32
    )
    port map (
      clk          => clk,
      address_word => pc_out(17 downto 0),
      write_enable => '0',
      write_data   => (others => '0'),
      read_data    => memory_data
    );
  -- ============================== Decode Stage =============================
  controlunit_inst: entity work.ControlUnit
    port map (
      OpCode         => memory_data(31 downto 27),
      reset          => '0',
      IsRetINT       => IsRetINT,
      ChooseZero     => ChooseZero,
      CallOrINT      => CallOrINT,
      AddressType    => AddressType,
      MemoryRead     => MemoryRead,
      MemoryWrite    => MemoryWrite,
      SPDir          => SPDir,
      Jump           => Jump,
      BranchType     => BranchType,
      FlagRestore    => FlagRestore,
      INTindex       => INTindex,
      ALUSource      => ALUSource,
      RegDst         => RegDst,
      NeedsImmediate => NeedsImmediate,
      RemoveFreeze   => RemoveFreeze,
      HltFreeze      => HltFreeze,
      MemToReg       => MemToReg,
      RegWrite       => RegWrite,
      WriteOutput    => WriteOutput,
      IsSwap         => IsSwap,
      SPWrite        => SPWrite,
      IsINT          => IsINT,
      IsRet          => IsRet
    );

  registerfile_inst: entity work.RegisterFile
    port map (
      clk          => clk,
      rst          => '0',
      write_enable => RegWrite,
      read_addr_1  => memory_data(26 downto 24),
      read_addr_2  => memory_data(23 downto 21),
      write_addr   => memory_data(20 downto 18),
      write_data   => alu_result,
      read_data_1  => rs,
      read_data_2  => rt
    );
  -- ============================== Execute Stage ============================
  alu_control_inst: entity work.ALU_Control
    port map (
      OpCode  => memory_data(31 downto 27),
      ALU_Sel => alu_sel
    );

  alu_inst: entity work.ALU
    port map (
      A       => rs,
      B       => rt,
      ALU_Sel => alu_sel,
      Result  => alu_result,
      Flags   => alu_flags
    );
  -- ============================== Memory Stage =============================

  -- ============================== Writeback Stage ==========================
end architecture;
