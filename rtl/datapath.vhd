library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;


entity datapath is
    port (
        clk         : in  std_logic;
        rst         : in  std_logic;
        
        -- Signaux de/vers la MEMOIRE EXTERNE 
        Mem_ReadData: in  std_logic_vector(31 downto 0);
        Mem_Address : out std_logic_vector(31 downto 0);
        Mem_WriteData: out std_logic_vector(31 downto 0);

        -- Signaux venant du ctrl_unit FSM
        Pc_write    : in  std_logic;
        IR_write    : in  std_logic;
        Reg_write   : in  std_logic;
        IorD        : in  std_logic; 
        AluSrc_A    : in  std_logic_vector(1 downto 0);
        AluSrc_B    : in  std_logic_vector(1 downto 0); 
        Result_Src     : in  std_logic; 
        
        Alu_Ctrl      : in  std_logic_vector(3 downto 0);
        ImmSrc      : in  std_logic_vector(2 downto 0);

        -- Signaux vers le ctrl_unit FSM
        Zero        : out std_logic;
        Instr_out   : out std_logic_vector(31 downto 0)
    );
end entity datapath;

architecture rtl of datapath is
    -- Registres de sauvegarde (Pipeline inter-cycles)
    signal PC_reg    : std_logic_vector(31 downto 0);
    signal IR        : std_logic_vector(31 downto 0);
    signal MDR       : std_logic_vector(31 downto 0);
    signal A, B      : std_logic_vector(31 downto 0);
    signal ALUOut    : std_logic_vector(31 downto 0); 
    signal Old_PC    : std_logic_vector(31 downto 0);

    -- Signaux combinatoires (Fils)
    signal Result       : std_logic_vector(31 downto 0);
    signal SrcA_Mux     : std_logic_vector(31 downto 0);
    signal SrcB_Mux     : std_logic_vector(31 downto 0);
    signal ALUResult_raw: std_logic_vector(31 downto 0); 
    signal ImmExt_sig   : std_logic_vector(31 downto 0);
    signal rd1_sig      : std_logic_vector(31 downto 0);
    signal rd2_sig      : std_logic_vector(31 downto 0);

begin

    process(clk, rst)
    begin
        if rst = '1' then
            PC_reg <= (others => '0');
            IR     <= (others => '0');
            MDR    <= (others => '0');
            A      <= (others => '0');
            B      <= (others => '0');
            ALUOut <= (others => '0');
        elsif rising_edge(clk) then
            if Pc_write = '1' then
                PC_reg <= Result; 
            end if;
            
            if IR_write = '1' then
                IR <= Mem_ReadData;
                Old_PC <= PC_reg; -- On mémorise l'ancien PC pour les instructions JAL/JALR
            end if;

            MDR    <= Mem_ReadData;  -- On mémorise la lecture RAM
            A      <= rd1_sig;       -- On mémorise la sortie rs1
            B      <= rd2_sig;       -- On mémorise la sortie rs2
            ALUOut <= ALUResult_raw; -- On mémorise le calcul ALU pour le cycle suivant
        end if;
    end process;    

    -- Multiplexeurs
    instr_out <= IR;
    Mem_WriteData <= B; -- Pour les instructions STORE

    -- 1. MUX Adresse : PC (Fetch) ou ALUOut (Load/Store)
    Mem_Address <= PC_reg when IorD = '0' else ALUOut;

    -- 2. MUX ALU Entrée A : PC, Old_PC, Reg A, ou Zéro
    SrcA_Mux <= PC_reg      when AluSrc_A = "00" else
            Old_PC      when AluSrc_A = "01" else
            A           when AluSrc_A = "10" else
            x"00000000"; -- when "11" (Le fameux Zéro pour le LUI !)

    -- 3. MUX ALU Entrée B : Reg B, +4, ou Immédiat
    SrcB_Mux <= B           when AluSrc_B = "00" else
                x"00000004" when AluSrc_B = "01" else
                ImmExt_sig;

    -- 4. MUX Résultat Final : ALU actuel ou Donnée Mémoire mémorisée
    Result <= ALUResult_raw when Result_Src = '0' else MDR;

    -- INSTANCIATIONS
    alu_inst : entity work.alu
        port map (
            SrcA       => SrcA_Mux,
            SrcB       => SrcB_Mux,
            Alu_Ctrl     => Alu_Ctrl,
            Alu_Result => ALUResult_raw,
            Zero       => Zero
        );

    reg_file_inst : entity work.reg_file
        port map (
            clk => clk,
            we  => Reg_write,
            rs1 => IR(19 downto 15),
            rs2 => IR(24 downto 20),
            rd  => IR(11 downto 7),
            wd  => Result,
            rd1 => rd1_sig,
            rd2 => rd2_sig
        );

    imm_gen_inst : entity work.imm_gen
        port map (
            instr   => IR,
            ImmSrc  => ImmSrc,
            Imm_Ext => ImmExt_sig
        );  

end architecture rtl;