library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity ALU_Control is
    Port ( 
        OpCode  : in  STD_LOGIC_VECTOR(4 downto 0);
        ALU_Sel : out STD_LOGIC_VECTOR(3 downto 0)
    );
end ALU_Control;

architecture Behavioral of ALU_Control is
begin
    process(OpCode)
    begin
        -- Default: NOP / MOV A (0000)
        ALU_Sel <= "0000"; 
        
        case OpCode is
            
            -- === ARITHMETIC & LOGIC ===
            when "00000" => ALU_Sel <= "0010"; -- ADD  (Rdst, Rsrc1, Rsrc2)
            when "00001" => ALU_Sel <= "0011"; -- SUB  (Rdst, Rsrc1, Rsrc2)
            when "00010" => ALU_Sel <= "0100"; -- AND  (Rdst, Rsrc1, Rsrc2)
            when "00011" => ALU_Sel <= "0000"; -- SWAP (Uses Datapath swapping, ALU passes A)
            when "00100" => ALU_Sel <= "0101"; -- NOT  (Rdst)
            when "00101" => ALU_Sel <= "0000"; -- MOV  (Rsrc, Rdst) -> Pass A
            when "00110" => ALU_Sel <= "0110"; -- INC  (Rdst) -> A + 1
            when "00111" => ALU_Sel <= "0010"; -- IADD (Rdst, Rsrc1, Imm) -> Uses ADD

            -- === MEMORY ADDRESSING ===
            -- User Rule: Immediate IS the effective address. ALU just passes it.
            when "01000" => ALU_Sel <= "0010"; -- LDD  (Pass Offset/Imm on B)
            when "01001" => ALU_Sel <= "0010"; -- STD  (Pass Offset/Imm on B)
            when "01010" => ALU_Sel <= "0001"; -- LDM  (Pass Imm on B)

            -- === STACK OPERATIONS ===
            when "01011" => ALU_Sel <= "0111"; -- PUSH (SP - 1) -> DEC
            when "01100" => ALU_Sel <= "0110"; -- POP  (SP + 1) -> INC

            -- === I/O ===
            when "01101" => ALU_Sel <= "0000"; -- OUT  (Pass Reg A)
            when "01110" => ALU_Sel <= "0001"; -- IN   (Pass Input Port on B)

            -- === BRANCHING (ALU usually idle or passes A) ===
            when "01111" => ALU_Sel <= "0000"; -- JZ
            when "10000" => ALU_Sel <= "0000"; -- JN
            when "10001" => ALU_Sel <= "0000"; -- JC
            when "10010" => ALU_Sel <= "0000"; -- JMP
            
            -- === SUBROUTINES & INTERRUPTS (Stack Math) ===
            when "10011" => ALU_Sel <= "0111"; -- CALL (Push PC -> SP - 1 -> DEC)
            when "10100" => ALU_Sel <= "0110"; -- RTI  (Pop PC  -> SP + 1 -> INC)
            
            -- Interrupts (Push PC -> SP - 1 -> DEC)
            when "10101" => ALU_Sel <= "0111"; -- INT M[1]
            when "10110" => ALU_Sel <= "0111"; -- INT M[2]
            when "10111" => ALU_Sel <= "0111"; -- INT M[3]

            -- === SPECIAL / FLAGS ===
            when "11000" => ALU_Sel <= "0000"; -- HLT
            when "11001" => ALU_Sel <= "1000"; -- SETC (Force Carry = 1)
            when "11010" => ALU_Sel <= "0110"; -- RET  (Pop PC -> SP + 1 -> INC)
            when "11011" => ALU_Sel <= "0000"; -- NOP (Explicit OpCode)
            
            when others  => ALU_Sel <= "0000"; -- Safety Default
        end case;
    end process;
end Behavioral;