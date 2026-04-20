library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity imm_gen is
    Port (
        instr   : in  std_logic_vector(31 downto 0); 
        ImmSrc  : in  std_logic_vector(2 downto 0);  
        Imm_Ext : out std_logic_vector(31 downto 0) 
    );
end imm_gen;

architecture Behavioral of imm_gen is
begin
    
    process(instr, ImmSrc)
    begin
        case ImmSrc is
            
            -- Type I (ex: addi, lw, jalr)
            when "000" => 
                Imm_Ext <= std_logic_vector(resize(signed(instr(31 downto 20)), 32));

            -- Type S (ex: sw)
            
            when "001" => 
                Imm_Ext <= std_logic_vector(resize(signed(instr(31 downto 25) & instr(11 downto 7)), 32));

            -- Type B (ex: beq, bne)
            
            when "010" => 
                Imm_Ext <= std_logic_vector(resize(signed(instr(31) & instr(7) & instr(30 downto 25) & instr(11 downto 8) & '0'), 32));

            -- Type J (ex: jal)
        
            when "011" => 
                Imm_Ext <= std_logic_vector(resize(signed(instr(31) & instr(19 downto 12) & instr(20) & instr(30 downto 21) & '0'), 32));

            -- Type U (ex: lui, auipc)
            when "100" => 
                Imm_Ext <= instr(31 downto 12) & x"000";

        
            when others => 
                Imm_Ext <= (others => '0');
                
        end case;
    end process;

end Behavioral;