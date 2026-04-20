library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity memory is
    port (
        clk      : in  std_logic;
        we       : in  std_logic;
        Adress  : in  std_logic_vector(31 downto 0);
        Write_Data  : in  std_logic_vector(31 downto 0);
        Read_Data : out std_logic_vector(31 downto 0)
    );
end entity;


architecture Behavioral of memory is

    type ram_type is array (0 to 63) of std_logic_vector(31 downto 0);
    
    signal RAM : ram_type := (
        0 => x"00500293", -- Adresse 0x00 : addi x5, x0, 5  (x5 = 5)
        1 => x"00A00313", -- Adresse 0x04 : addi x6, x0, 10 (x6 = 10)
        2 => x"006283B3", -- Adresse 0x08 : add  x7, x5, x6 (x7 = 15)
        3 => x"02702423", -- Adresse 0x0C : sw   x7, 40(x0) (Stocke 15 à l'adresse 40)
        4 => x"0000006F", -- Adresse 0x10 : jal  x0, 0      (Boucle infinie sur place)
        others => x"00000000" 
    );

begin

    process(clk)
    begin
        if rising_edge(clk) then
            
            if we = '1' then
                RAM(to_integer(unsigned(Adress(7 downto 2)))) <= Write_Data;
            end if;
            
        end if;
    end process;
    Read_Data <= RAM(to_integer(unsigned(Adress(7 downto 2))));

end Behavioral;
