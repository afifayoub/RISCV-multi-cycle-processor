library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity alu is
    port (
        SrcA       : in  std_logic_vector(31 downto 0);
        SrcB      : in  std_logic_vector(31 downto 0);
        Alu_Ctrl     : in  std_logic_vector(3 downto 0);
        Alu_Result : out std_logic_vector(31 downto 0);
        Zero     : out std_logic 
    );
end entity alu;

architecture rtl of alu is
    signal result : std_logic_vector(31 downto 0);
begin
    process(SrcA, SrcB, Alu_Ctrl)
    begin
        case Alu_Ctrl is

            -- Arithmetic
            when "0000" => result <= std_logic_vector(signed(SrcA) + signed(SrcB)); -- ADD
            when "0001" => result <= std_logic_vector(signed(SrcA) - signed(SrcB)); -- SUB

            -- Logic
            when "0010" => result <= SrcA and SrcB; -- AND
            when "0011" => result <= SrcA or SrcB;  -- OR
            when "0100" => result <= SrcA xor SrcB; -- XOR

            -- Comparison
            when "0101" =>  -- SLT
                if signed(SrcA) < signed(SrcB) then
                    result <= x"00000001";
                else
                    result <= x"00000000";
                end if;

            -- Shifts
            when "0110" =>  -- SLL
                result <= std_logic_vector(shift_left(unsigned(SrcA), to_integer(unsigned(SrcB(4 downto 0)))));

            when "0111" =>  -- SRL
                result <= std_logic_vector(shift_right(unsigned(SrcA), to_integer(unsigned(SrcB(4 downto 0)))));

            when "1000" =>  -- SRA
                result <= std_logic_vector(shift_right(signed(SrcA), to_integer(unsigned(SrcB(4 downto 0)))));

            when others =>
                result <= (others => '0');

        end case;
    end process;

        Alu_Result <= result;
        
        Zero <= '1' when result = x"00000000" else '0';
end architecture rtl;