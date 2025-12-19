library IEEE;
  use IEEE.std_logic_1164.all;
  use IEEE.numeric_std.all;

entity STD_PUSH_Forward_Unit is
  port (
    EX_MEM_Rd           : in  std_logic_vector(2 downto 0);
    EX_MEM_RegWrite     : in  std_logic;
    MEM_WB_Rd           : in  std_logic_vector(2 downto 0);
    MEM_WB_RegWrite     : in  std_logic;
    ID_EX_Rt            : in  std_logic_vector(2 downto 0);
    EX_MEM_ReadAddress1 : in  std_logic_vector(2 downto 0);
    MEM_WB_ReadAddress1 : in  std_logic_vector(2 downto 0);
    Special_Forward     : out std_logic_vector(1 downto 0)
  );
end entity;

architecture stdPushUnit of STD_PUSH_Forward_Unit is
begin
  Special_Forward <= "10" when (EX_MEM_RegWrite = '1' and EX_MEM_Rd = ID_EX_Rt) -- EX Forwarding
else
                     "01" when (MEM_WB_RegWrite = '1' and MEM_WB_Rd = ID_EX_Rt) -- Memory Forwarding (lower priority)
    -- else "11" when (EX_MEM_Rd=ID_EX_Rt)    -- IN Forward  (conditions are hard leave it for now)                     
else
                     "00"; --Default case

end architecture;
