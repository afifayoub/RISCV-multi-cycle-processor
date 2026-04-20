library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity alu_ctrl is
    Port (
        ALUOp    : in  std_logic_vector(1 downto 0); 
        funct3   : in  std_logic_vector(2 downto 0); 
        funct7b5 : in  std_logic;                   
        opb5     : in  std_logic;                 
        Alu_Ctrl : out std_logic_vector(3 downto 0)  
    );
end alu_ctrl;

architecture rtl of alu_ctrl is
begin
    process(ALUOp, funct3, funct7b5, opb5)
    begin
        case ALUOp is
            
            when "00" => 
                Alu_Ctrl <= "0000"; 
                
            when "01" => 
                Alu_Ctrl <= "0001";
                
            when "10" => 
                case funct3 is
                    when "000" => 
                        if (opb5 = '1' and funct7b5 = '1') then Alu_Ctrl <= "0001"; -- SUB
                        else Alu_Ctrl <= "0000"; 
                        end if;
                        
                    when "111" => Alu_Ctrl <= "0010"; 
                    when "110" => Alu_Ctrl <= "0011"; 
                    when "100" => Alu_Ctrl <= "0100"; 
                    when "010" => Alu_Ctrl <= "0101"; 
                    when "001" => Alu_Ctrl <= "0110";
                    when "101" => 
                        if funct7b5 = '1' then Alu_Ctrl <= "1000"; 
                        else Alu_Ctrl <= "0111"; 
                        end if;
                        
                    when others => Alu_Ctrl <= "0000";
                end case;
                
            when others => 
                Alu_Ctrl <= "0000";
        end case;
    end process;
end rtl;