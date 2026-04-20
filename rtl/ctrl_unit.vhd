library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ctrl_unit is
    port (
        clk          : in  std_logic;
        reset        : in  std_logic;
        
        -- entries from datapath
        zero         : in  std_logic;
        instr        : in  std_logic_vector(31 downto 0); 
        
        -- Sorties vers datapath
        IR_write     : out std_logic;
        PC_write     : out std_logic;
        Reg_write    : out std_logic;
        Mem_write    : out std_logic;
    
        IorD         : out std_logic;
        AluSrc_A     : out std_logic_vector(1 downto 0); 
        AluSrc_B     : out std_logic_vector(1 downto 0);
        Result_Src   : out std_logic;

        Alu_Ctrl     : out std_logic_vector(3 downto 0);
        ImmSrc       : out std_logic_vector(2 downto 0)
    );
end entity ctrl_unit;

architecture rtl of ctrl_unit is

    signal opcode : std_logic_vector(6 downto 0);

    type state_type is (
        Fetch, Decode, 
        MemAdr, MemRead, MemWB, MemWriteS, 
        ALUExec, ALUWB, 
        BranchComp, BranchTaken,
        LuiCalc, LuiWB,
        AuipcCalc, AuipcWB,
        JalLink, JalTaken,
        JalrLink, JalrTaken
    );
    signal current_state, next_state : state_type;
    
    -- signal de communication avec l'alu_ctrl
    signal alu_sig : std_logic_vector(1 downto 0);

begin
    
    opcode <= instr(6 downto 0);

    -- Décodeur Immédiat
  
    process(opcode)
    begin
        case opcode is
            when "0100011" => ImmSrc <= "001"; -- S-Type (Store)
            when "1100011" => ImmSrc <= "010"; -- B-Type (Branch)
            when "1101111" => ImmSrc <= "011"; -- J-Type (JAL)
            when "0110111" | "0010111" => ImmSrc <= "100"; -- U-Type
            when others    => ImmSrc <= "000"; -- I-Type & R-Type
        end case;
    end process;

    -- Instance ALU Decoder
    U_ALU_CTRL : entity work.alu_ctrl
        port map (
            ALUOp    => alu_sig,
            funct3   => instr(14 downto 12),
            funct7b5 => instr(30),
            opb5     => instr(5),
            Alu_Ctrl => Alu_Ctrl
        );

    
    -- FSM : Sequentielle
    process(clk, reset)
    begin
        if reset = '1' then
            current_state <= Fetch;
        elsif rising_edge(clk) then
            current_state <= next_state;
        end if;
    end process;

    -- FSM : Combinatoire
    process(current_state, zero, opcode)
    begin 
        IR_write   <= '0'; 
        PC_write   <= '0';
        Reg_write  <= '0';
        Mem_write  <= '0'; 
        IorD       <= '0'; -- 0=PC, 1=ALUOut
        AluSrc_A   <= "00"; -- 00=PC, 01=Old_PC, 10=Reg A, 11=Zéro (pour LUI)
        AluSrc_B   <= "00"; -- 00=Reg B, 01=4, 10=Imm 
        Result_Src <= '0'; -- 0=ALU, 1=RAM
        alu_sig    <= "00"; -- 00=ADD, 01=SUB, 10=R-Type/I-Type
        next_state <= Fetch; 
        
        case current_state is
            
            when Fetch => 
                IR_write   <= '1'; 
                IorD       <= '0'; 
                AluSrc_A   <= "00"; 
                AluSrc_B   <= "01"; 
                alu_sig    <= "00"; 
                PC_write   <= '1'; 
                next_state <= Decode;

            when Decode => 
                case opcode is
                    when "0000011" | "0100011" => next_state <= MemAdr; 
                    when "0110111"             => next_state <= LuiCalc; 
                    when "0010111"             => next_state <= AuipcCalc; 
                    when "0110011" | "0010011" => next_state <= ALUExec; 
                    when "1101111"             => next_state <= JalLink; 
                    when "1100111"             => next_state <= JalrLink; 
                    when "1100011"             => next_state <= BranchComp;
                    when others                => next_state <= Fetch;
                end case;

            -- 2. data 
            when MemAdr =>
                AluSrc_A <= "10";
                AluSrc_B <= "10"; 
                alu_sig  <= "00";
                if opcode = "0000011" then next_state <= MemRead; 
                else next_state <= MemWriteS;
                end if;

            when MemWriteS =>
                IorD      <= '1';
                Mem_write <= '1'; 
                next_state <= Fetch;

            when MemRead =>
                IorD       <= '1'; 
                next_state <= MemWB;

            when MemWB =>
                Result_Src <= '1'; 
                Reg_write  <= '1'; 
                next_state <= Fetch;

            -- 3. ALU
            when ALUExec =>
                AluSrc_A <= "10"; 
                alu_sig  <= "10"; 
                if opcode = "0010011" then AluSrc_B <= "10"; -- I-Type
                else AluSrc_B <= "00"; end if;               -- R-Type
                next_state <= ALUWB;

            when ALUWB =>
                AluSrc_A <= "10"; 
                alu_sig  <= "10"; 
                if opcode = "0010011" then AluSrc_B <= "10"; 
                else AluSrc_B <= "00"; end if;
                Result_Src <= '0'; 
                Reg_write  <= '1'; 
                next_state <= Fetch;
                
            -- 4. Branch
            when BranchComp =>
                AluSrc_A <= "10"; AluSrc_B <= "00"; alu_sig <= "01"; 
                if zero = '1' then next_state <= BranchTaken; 
                else next_state <= Fetch; end if;

            when BranchTaken =>
                AluSrc_A <= "01"; AluSrc_B <= "10"; alu_sig <= "00"; 
                PC_write <= '1'; next_state <= Fetch;

            -- 5. Chemin U-Type (LUI, AUIPC)
            when LuiCalc =>
                AluSrc_A <= "11"; AluSrc_B <= "10"; alu_sig <= "00"; 
                next_state <= LuiWB;

            when LuiWB =>
                AluSrc_A <= "11"; AluSrc_B <= "10"; alu_sig <= "00"; 
                Result_Src <= '0'; Reg_write <= '1'; next_state <= Fetch;

            when AuipcCalc =>
                AluSrc_A <= "01"; AluSrc_B <= "10"; alu_sig <= "00"; 
                next_state <= AuipcWB;

            when AuipcWB =>
                AluSrc_A <= "01"; AluSrc_B <= "10"; alu_sig <= "00"; 
                Result_Src <= '0'; Reg_write <= '1'; next_state <= Fetch;

            -- 6. Chemin J-TYPE (JAL, JALR)
            when JalLink =>
                AluSrc_A <= "01"; AluSrc_B <= "01"; alu_sig <= "00"; 
                Result_Src <= '0'; Reg_write <= '1'; next_state <= JalTaken;

            when JalTaken =>
                AluSrc_A <= "01"; AluSrc_B <= "10"; alu_sig <= "00"; 
                PC_write <= '1'; next_state <= Fetch;

            when JalrLink =>
                AluSrc_A <= "01"; AluSrc_B <= "01"; alu_sig <= "00"; 
                Result_Src <= '0'; Reg_write <= '1'; next_state <= JalrTaken;

            when JalrTaken =>
                AluSrc_A <= "10"; AluSrc_B <= "10"; alu_sig <= "00"; 
                PC_write <= '1'; next_state <= Fetch;

            when others =>
                next_state <= Fetch;
                
        end case;
    end process;
                    
end architecture rtl;