# RISC-V 32-bit Multicycle Processor in VHDL

## 📌 About The Project

This repository contains the complete RTL design and simulation environment for a 32-bit **Multicycle** Microprocessor based on the open-source RISC-V (RV32I) instruction set architecture.

The processor is entirely modeled in VHDL and verified using ModelSim. Unlike a single-cycle design, this architecture breaks down instruction execution into multiple discrete steps (3 to 5 clock cycles per instruction) managed by a **Finite State Machine (FSM)**. It features a unified memory architecture (von Neumann) to share hardware resources efficiently and successfully executes R-Type, I-Type, S-Type, B-Type, J-Type, and U-Type instructions. This allows for complex control flows, function calls, and the loading of 32-bit large immediate values.

## ⚙️ Specifications

* **ISA:** RISC-V 32-bit Integer Base (RV32I)
* **Datapath:** Multicycle execution (Variable: 3 to 5 cycles/instruction)
* **Control Logic:** Centralized FSM (Finite State Machine) + Decentralized ALU Decoder
* **Memory Architecture:** Unified Memory (Instruction and Data share the same RAM)
* **Data Width:** 32-bit (Registers, ALU, Data Bus, Address Bus)
* **Registers:** 32 general-purpose registers (`x0` to `x31`), with `x0` hardwired to zero.
* **Optimizations:** Implements an `Old_PC` register in the datapath to ensure accurate branch/jump target calculations without FSM delay artifacts.

## 🛠️ Supported Instructions

The Control Unit and Datapath are capable of decoding and executing the following instructions:

| Type | Instructions |
| :--- | :--- |
| **R-Type** | `ADD`, `SUB`, `AND`, `OR`, `XOR`, `SLT`, `SLL`, `SRL`, `SRA` |
| **I-Type** | `ADDI`, `ANDI`, `ORI`, `XORI`, `SLTI`, `SLLI`, `SRLI`, `SRAI`, `LW`, `JALR` |
| **S-Type** | `SW` (Store Word) |
| **B-Type** | `BEQ` (Branch if Equal), `BNE` (Branch if Not Equal) |
| **J-Type** | `JAL` (Jump and Link) |
| **U-Type** | `LUI` (Load Upper Immediate), `AUIPC` (Add Upper Immediate to PC) |

## 📁 Repository Structure

```text
RISC-V_Multicycle/
│
├── rtl/                  # RTL Hardware Sources
│   ├── alu.vhd           # Arithmetic Logic Unit
│   ├── alu_ctrl.vhd      # Decentralized ALU Control Logic
│   ├── ctrl_unit.vhd     # Main Control Unit (FSM)
│   ├── datapath.vhd      # Main Datapath wiring (Registers, Muxes, Old_PC)
│   ├── memory.vhd        # Unified Memory (RAM for Instructions & Data)
│   ├── imm_gen.vhd       # Immediate Generator (Handles Sign & Zero Extensions)
│   ├── reg_file.vhd      # 32x32-bit Register File
│   └── cpu.vhd           # Top-Level Processor Module
│
├── tb/                   # Testbenches
│   └── tb_cpu.vhd         # Simulation testbench for the Top-Level CPU
│
└── sim/                  # Simulation Scripts
    └── run_sim.do        # ModelSim automated compilation
```


