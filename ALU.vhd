library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ALU is
    Port ( 
        A       : in  STD_LOGIC_VECTOR(31 downto 0); -- Operand 1 (Register)
        B       : in  STD_LOGIC_VECTOR(31 downto 0); -- Operand 2 (Register or Immediate)
        ALU_Sel : in  STD_LOGIC_VECTOR(3 downto 0);  -- Operation Selector
        Result  : out STD_LOGIC_VECTOR(31 downto 0); -- Result
        Flags   : out STD_LOGIC_VECTOR(2 downto 0)   -- Flags: (2=C, 1=N, 0=Z)
    );
end ALU;

architecture Behavioral of ALU is
    -- 33-bit signal to capture Carry (Overflow)
    signal result_temp : unsigned(32 downto 0);
    
    signal a_u : unsigned(32 downto 0);
    signal b_u : unsigned(32 downto 0);
begin
    -- Resize to 33 bits (zero padding MSB)
    -- TODO SIGN
    a_u <= resize(unsigned(A), 33);
    b_u <= resize(unsigned(B), 33);

    process(A, B, ALU_Sel, a_u, b_u)
    begin
        result_temp <= (others => '0');
        
        case ALU_Sel is
            when "0000" => result_temp <= a_u;           -- MOV A (Pass A)
            when "0001" => result_temp <= b_u;           -- MOV B (Pass B / Immediate)
            when "0010" => result_temp <= a_u + b_u;     -- ADD
            when "0011" => result_temp <= a_u - b_u;     -- SUB
            when "0100" => result_temp <= a_u and b_u;   -- AND
            when "0101" => result_temp <= not a_u;       -- NOT
            when "0110" => result_temp <= a_u + 1;       -- INC
            when "0111" => result_temp <= a_u - 1;       -- DEC
            when "1000" => result_temp <= (others => '0'); -- SETC (Handled in flags)
            when others => result_temp <= (others => '0');
        end case;
    end process;

    -- Drive Result (lower 32 bits)
    Result <= std_logic_vector(result_temp(31 downto 0));

    -- Drive Flags
    -- Zero Flag (Z): 1 if result is zero
    Flags(0) <= '1' when (result_temp(31 downto 0) = x"00000000") else '0';
    
    -- Negative Flag (N): 1 if MSB (bit 31) is 1
    Flags(1) <= result_temp(31);
    
    -- Carry Flag (C): 
    -- If Op is SETC ("1000"), force 1. 
    -- Otherwise, take the 33rd bit (index 32).
    Flags(2) <= '1' when (ALU_Sel = "1000") else result_temp(32);

end Behavioral;