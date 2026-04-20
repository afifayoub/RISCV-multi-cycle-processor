library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity cpu is
    port (
        clk : in std_logic;
        rst : in std_logic
    );
end entity cpu;

architecture rtl of cpu is

    signal instr : std_logic_vector(31 downto 0);
    signal mem_read_data : std_logic_vector(31 downto 0);
    signal mem_address : std_logic_vector(31 downto 0);
    signal mem_write_data : std_logic_vector(31 downto 0);
    signal alu_op : std_logic_vector(3 downto 0);
    signal alu_src : std_logic;
    signal IR_write : std_logic;
    signal Pc_write : std_logic;
    signal Reg_write : std_logic;
    signal Mem_write : std_logic;
    signal IorD : std_logic;
    signal AluSrc_A : std_logic_vector(1 downto 0);
    signal AluSrc_B : std_logic_vector(1 downto 0);
    signal Result_Src : std_logic;
    signal Alu_Ctrl : std_logic_vector(3 downto 0);
    signal ImmSrc : std_logic_vector(2 downto 0);
    signal zero : std_logic;

    

begin

    ctrl_inst : entity work.ctrl_unit
        port map (
            clk        => clk,
            reset        => rst, 
            Instr   => instr,
            Zero       => zero,
            
            Pc_write   => Pc_write,
            IR_write   => IR_write,
            Reg_write  => Reg_write,
            Mem_write  => Mem_write, 
            IorD       => IorD,
            AluSrc_A   => AluSrc_A,
            AluSrc_B   => AluSrc_B,
            Result_Src    => Result_Src,
            Alu_Ctrl   => Alu_Ctrl,
            ImmSrc     => ImmSrc
        );


    datapath_inst : entity work.datapath
        port map (
            clk           => clk,
            rst           => rst,
            
            -- Mémoire <-> Datapath
            Mem_ReadData  => mem_read_data,
            Mem_Address   => mem_address,
            Mem_WriteData => mem_write_data,
            
            -- Contrôle <-> Datapath
            Pc_write      => Pc_write,
            IR_write      => IR_write,
            Reg_write     => reg_write,
            IorD          => IorD,
            AluSrc_A      => AluSrc_A,
            AluSrc_B      => AluSrc_B,
            Result_Src       => Result_Src,
            Alu_Ctrl      => Alu_Ctrl,
            ImmSrc        => ImmSrc,
            Zero          => zero,
            Instr_out     => instr
        );

    memory_inst : entity work.memory
        port map (
            clk => clk,
            we => mem_write,
            adress => mem_address,
            write_data => mem_write_data,
            read_data => mem_read_data
        );

end architecture rtl;