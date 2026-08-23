# 32-Bit RISC Mini Processor Architecture

A modular, multi-cycle **32-bit RISC-like Processor** designed and implemented in **Verilog (IEEE 1364-2005)** and **SystemVerilog (IEEE 1800-2012)**.

This repository contains the complete register-transfer level (RTL) design, hierarchical arithmetic and logic units (ALU), multi-cycle Finite State Machine (FSM) control unit, load/store execution subsystem, instruction and data memories, and simulation testbenches executing algorithms such as Booth's Multiplication and Insertion Sort.

---

## Table of Contents

- [Overview](#overview)
- [Key Features](#key-features)
- [Architecture & Datapath](#architecture--datapath)
  - [Register Bank (`register_bank`)](#register-bank-register_bank)
  - [Arithmetic Logic Unit (`alu_wrapper`)](#arithmetic-logic-unit-alu_wrapper)
  - [Load/Store Subsystem (`load_store`)](#loadstore-subsystem-load_store)
  - [Register Transfer & Conditional Move (`reg_transfer`)](#register-transfer--conditional-move-reg_transfer)
  - [Memory Architecture (`memory` & `memory_lookup`)](#memory-architecture-memory--memory_lookup)
- [Instruction Set Architecture (ISA)](#instruction-set-architecture-isa)
  - [Instruction Formats](#instruction-formats)
  - [R-Type Instructions](#r-type-instructions)
  - [I-Type Instructions](#i-type-instructions)
  - [Branch & Control Instructions](#branch--control-instructions)
  - [Memory Access Instructions](#memory-access-instructions)
- [Control Unit & FSM](#control-unit--fsm)
- [Demonstration Programs](#demonstration-programs)
  - [1. Booth's Multiplication Algorithm](#1-booths-multiplication-algorithm)
  - [2. 10-Integer Insertion Sort](#2-10-integer-insertion-sort)
  - [3. Cumulative Summation Loop](#3-cumulative-summation-loop)
- [Directory Structure](#directory-structure)
- [Getting Started & Simulation](#getting-started--simulation)
  - [Prerequisites](#prerequisites)
  - [Running the Simulation](#running-the-simulation)
  - [Waveform Analysis with GTKWave](#waveform-analysis-with-gtkwave)

---

## Overview

The processor implements a customized 32-bit RISC architecture with 32 general-purpose registers, 32-bit data memory, synchronous instruction memory (ROM), and a comprehensive multi-cycle controller. The design adheres to clean modularization with structural modeling for sub-components (such as bitwise logic gates, cascaded full adders, and barrel shifters) and behavioral FSMs for high-level sequencing.

---

## Key Features

- **32-Bit Datapath**: 32-bit internal registers, 32-bit ALU operations, 32-bit memory word width, and 32-bit instructions.
- **Register File (`R0`–`R31`)**: 32 general-purpose 32-bit registers with dual synchronous/asynchronous read ports and a single synchronous write port. Register `R0` is hardwired to `0x00000000` (read-only zero).
- **Hierarchical ALU**:
  - Full addition & subtraction using 4-bit, 8-bit, 16-bit, and 32-bit adder hierarchies.
  - Bitwise operations: `AND`, `OR`, `XOR`, `NOR`, `NOT`.
  - Shift operations: Logical Left (`SL`), Logical Right (`SRL`), Arithmetic Right (`SRA`).
  - Specialized functions: Set-on-Less-Than (`SLT`), Load Upper Immediate (`LUI`), and Hamming Weight / Population Count (`HAM`).
- **Load/Store Unit**: Base register + 16-bit sign-extended offset addressing for memory access with multi-cycle handshake synchronization.
- **Register-to-Register Transfer**: Unconditional `MOVE` and conditional move `CMOV` (`Rx = (Ry < Rz) ? Ry : Rz`).
- **Multi-Cycle FSM Control Unit**: Clean multi-cycle execution handling instruction fetch, synchronous ROM latency, decoding, execution handshakes, branch resolution, and write-back.
- **Packaged Data Structures**: SystemVerilog packages (`register_pkg`, `memory_pkg`) for clean simulation model encapsulation.

---

## Architecture & Datapath

```
                    +---------------------------------------+
                    |           Instruction Memory          |
                    |             (memory_lookup)           |
                    +-------------------+-------------------+
                                        | [31:0] Instruction (ir)
                                        v
+-------------------------------------------------------------------------------+
|                                Control Unit                                   |
|   (FSM: FETCH -> WAIT_MEM -> DECODE -> EXECUTE -> WAIT_ALU / BRANCH / LS)     |
+---------+-------------------+-------------------+-------------------+---------+
          |                   |                   |                   |
          | Reg Read Addrs    | Opcode / Funct    | Imm / Offset      | Handshake
          v                   v                   v                   v
+-------------------+   +-------------------+   +-------------------+ +---------+
|   Register Bank   |-->|    ALU Wrapper    |-->|    Load / Store   | |  Branch |
|   (R0 - R31)      |   | (Add/Sub/Logic/   |   |    Subsystem      | | Compare |
|   R0 = 0x00000000 |   |  Shift/Ham/SLT)   |   |  (Data Memory)    | | (tmrb2) |
+-------------------+   +-------------------+   +-------------------+ +---------+
          ^                                               |
          +----------------- Write-Back Bus --------------+
```

### Register Bank (`register_bank`)
- **Capacity**: 32 registers $\times$ 32-bit (`R0` through `R31`).
- **Zero Register**: Any read from `R0` returns `32'h00000000`. Any write targeted at `R0` is ignored.
- **Ports**: Dual read ports (`readAddr1`, `readAddr2` $\to$ `readData1`, `readData2`) and one write port (`writeAddr`, `writeData`, `writeEnable`).
- **Package Encapsulation**: Shared via `register_pkg::registers`.

### Arithmetic Logic Unit (`alu_wrapper`)
The ALU wrapper is parameterized and modularly composed of dedicated functional blocks:
1. **Adder/Subtractor (`add_sub_32bit`)**: Constructed hierarchically from 16-bit (`add_16bit`), 8-bit (`and_8_bit`, `or_8_bit`, `xor_8_bit`), 4-bit (`adder_4bit`), and 1-bit (`add`) sub-blocks. Supports `ADD`, `SUB`, `INC (+4)`, and `DEC (-4)` with overflow/sign flags.
2. **Bitwise Logic**: Dedicated 32-bit modules (`and_32bit`, `or_32bit`, `xor_32bit`, `nor_32bit`, and `NOT`).
3. **Barrel Shifter (`shift_32bit`)**: Supports logical left, arithmetic left, logical right, and arithmetic right shifts based on `shift_dir` and `shift_type`.
4. **Hamming Weight (`ham_32bit`)**: Computes the population count (number of active `1` bits) of a 32-bit word.
5. **Set-on-Less-Than (`SLT`)**: Evaluates signed and unsigned relative magnitude between operands.

### Load/Store Subsystem (`load_store`)
- Computes effective memory address: $\text{Addr} = \text{Reg}[R_{\text{base}}] + \text{sign\_extend}(\text{offset})$.
- Synchronizes with a dedicated sub-controller (`control_unit_load_store`) over memory read/write pulses.
- Interacts with 1024-word synchronous/asynchronous data memory (`memory`).

### Register Transfer & Conditional Move (`reg_transfer`)
- Supports direct register copying (`MOVE`) and ternary conditional moves (`CMOV`):
  $$\text{CMOV } R_x, R_y, R_z \implies R_x \leftarrow (R_y < R_z) \,?\, R_y : R_z$$

### Memory Architecture (`memory` & `memory_lookup`)
- **Instruction Memory (`memory_lookup`)**: 64-word (256-byte) synchronous instruction ROM, indexed via word address $\text{PC}[9:2]$.
- **Data Memory (`memory`)**: 1024-word (4096-byte) RAM array defined in `memory_pkg::memArray`.

---

## Instruction Set Architecture (ISA)

### Instruction Formats

#### 1. R-Type (Register-to-Register)
```
 31        26 25        21 20        16 15        11 10         6 5          0
+------------+------------+------------+------------+------------+------------+
|   Opcode   |    rs2     |    rs1     |     rd     |  Reserved  |   Funct    |
|   (6-bit)  |  (5-bit)   |  (5-bit)   |  (5-bit)   |  (5-bit)   |  (6-bit)   |
|   000000   |  Source 2  |  Source 1  |  Dest Reg  |   00000    |  Function  |
+------------+------------+------------+------------+------------+------------+
```

#### 2. I-Type (Immediate / Memory / Branch)
```
 31        26 25        21 20        16 15                                   0
+------------+------------+------------+--------------------------------------+
|   Opcode   |     rd     |    rs1     |          Immediate / Offset          |
|   (6-bit)  |  (5-bit)   |  (5-bit)   |               (16-bit)               |
|  Opcode ID |  Dest Reg  |  Source 1  |      Sign-extended Immediate         |
+------------+------------+------------+--------------------------------------+
```

---

### R-Type Instructions

| Mnemonic | Opcode (`[31:26]`) | Funct (`[5:0]`) | RTL / Operation | Description |
|:---------|:-------------------|:----------------|:----------------|:------------|
| **ADD**  | `6'b000000` (`0x00`) | `6'b010000` (`0x10`) | $R_d \leftarrow R_{s1} + R_{s2}$ | 32-bit Integer Addition |
| **SUB**  | `6'b000000` (`0x00`) | `6'b010001` (`0x11`) | $R_d \leftarrow R_{s1} - R_{s2}$ | 32-bit Integer Subtraction |
| **AND**  | `6'b000000` (`0x00`) | `6'b011000` (`0x18`) | $R_d \leftarrow R_{s1} \ \& \ R_{s2}$ | Bitwise Logical AND |
| **OR**   | `6'b000000` (`0x00`) | `6'b011001` (`0x19`) | $R_d \leftarrow R_{s1} \ \| \ R_{s2}$ | Bitwise Logical OR |
| **XOR**  | `6'b000000` (`0x00`) | `6'b011010` (`0x1A`) | $R_d \leftarrow R_{s1} \oplus R_{s2}$ | Bitwise Logical XOR |
| **NOR**  | `6'b000000` (`0x00`) | `6'b011011` (`0x1B`) | $R_d \leftarrow \sim(R_{s1} \ \| \ R_{s2})$ | Bitwise Logical NOR |
| **NOT**  | `6'b000000` (`0x00`) | `6'b000100` (`0x04`) | $R_d \leftarrow \sim R_{s1}$ | Bitwise Logical Inversion |
| **SL**   | `6'b000000` (`0x00`) | `6'b011100` (`0x1C`) | $R_d \leftarrow R_{s1} \ll R_{s2}[4:0]$ | Shift Left Logical |
| **SRL**  | `6'b000000` (`0x00`) | `6'b011110` (`0x1E`) | $R_d \leftarrow R_{s1} \gg R_{s2}[4:0]$ | Shift Right Logical |
| **SRA**  | `6'b000000` (`0x00`) | `6'b011111` (`0x1F`) | $R_d \leftarrow R_{s1} \ggg R_{s2}[4:0]$ | Shift Right Arithmetic (Signed) |
| **SLT**  | `6'b000000` (`0x00`) | `6'b001000` (`0x08`) | $R_d \leftarrow (R_{s1} < R_{s2}) \,?\, 1 : 0$ | Set on Less Than |
| **HAM**  | `6'b000000` (`0x00`) | `6'b000001` (`0x01`) | $R_d \leftarrow \text{popcount}(R_{s1})$ | Hamming Weight (1-bit Count) |

---

### I-Type Instructions

| Mnemonic | Opcode (`[31:26]`) | RTL / Operation | Description |
|:---------|:-------------------|:----------------|:------------|
| **ADDI** | `6'b110000` (`0x30`) | $R_d \leftarrow R_{s1} + \text{SignExt}(\text{Imm})$ | Add Immediate |
| **SUBI** | `6'b110001` (`0x31`) | $R_d \leftarrow R_{s1} - \text{SignExt}(\text{Imm})$ | Subtract Immediate |
| **ANDI** | `6'b111000` (`0x38`) | $R_d \leftarrow R_{s1} \ \& \ \text{SignExt}(\text{Imm})$ | Bitwise AND Immediate |
| **ORI**  | `6'b111001` (`0x39`) | $R_d \leftarrow R_{s1} \ \| \ \text{SignExt}(\text{Imm})$ | Bitwise OR Immediate |
| **XORI** | `6'b111010` (`0x3A`) | $R_d \leftarrow R_{s1} \oplus \text{SignExt}(\text{Imm})$ | Bitwise XOR Immediate |
| **NORI** | `6'b111011` (`0x3B`) | $R_d \leftarrow \sim(R_{s1} \ \| \ \text{SignExt}(\text{Imm}))$ | Bitwise NOR Immediate |
| **NOTI** | `6'b100100` (`0x24`) | $R_d \leftarrow \sim\text{SignExt}(\text{Imm})$ | Invert Immediate |
| **SLTI** | `6'b101000` (`0x28`) | $R_d \leftarrow (R_{s1} < \text{SignExt}(\text{Imm})) \,?\, 1 : 0$ | Set Less Than Immediate |
| **SLI**  | `6'b111100` (`0x3C`) | $R_d \leftarrow R_{s1} \ll \text{Imm}[4:0]$ | Shift Left Immediate |
| **SRLI** | `6'b111110` (`0x3E`) | $R_d \leftarrow R_{s1} \gg \text{Imm}[4:0]$ | Shift Right Logical Immediate |
| **SRAI** | `6'b111111` (`0x3F`) | $R_d \leftarrow R_{s1} \ggg \text{Imm}[4:0]$ | Shift Right Arithmetic Immediate |
| **LUI**  | `6'b100000` (`0x20`) | $R_d \leftarrow \{\text{Imm}[15:0], 16'h0000\}$ | Load Upper Immediate |

---

### Branch & Control Instructions

| Mnemonic | Opcode (`[31:26]`) | Condition | Target Address | Description |
|:---------|:-------------------|:----------|:---------------|:------------|
| **BR**   | `6'b000011` (`0x03`) | Unconditional | $\text{PC} \leftarrow \text{SignExt}(\text{Imm})$ | Direct Branch / Jump |
| **BZ**   | `6'b000110` (`0x06`) | $R_s - R_t == 0$ | $\text{PC} \leftarrow \text{SignExt}(\text{Imm})$ | Branch if Zero |
| **BPL**  | `6'b000101` (`0x05`) | $R_s - R_t > 0$ | $\text{PC} \leftarrow \text{SignExt}(\text{Imm})$ | Branch if Positive |
| **BMI**  | `6'b000100` (`0x04`) | $R_s - R_t < 0$ | $\text{PC} \leftarrow \text{SignExt}(\text{Imm})$ | Branch if Minus / Negative |
| **NOP**  | `6'b001010` (`0x0A`) | None | $\text{PC} \leftarrow \text{PC} + 4$ | No Operation |
| **HALT** | `6'b001001` (`0x09`) | None | $\text{PC} \leftarrow \text{PC}$ | Halt execution (stay in `DONE`) |

---

### Memory Access Instructions

| Mnemonic | Opcode (`[31:26]`) | Syntax | Effective Address | Operation |
|:---------|:-------------------|:-------|:------------------|:----------|
| **LD / LOAD**   | `6'b000001` (`0x01`) | `LD Rd, offset(Rb)` | $\text{Addr} = R_b + \text{SignExt}(\text{offset})$ | $R_d \leftarrow \text{Mem}[\text{Addr}]$ |
| **ST / STORE**  | `6'b000010` (`0x02`) | `ST Rs, offset(Rb)` | $\text{Addr} = R_b + \text{SignExt}(\text{offset})$ | $\text{Mem}[\text{Addr}] \leftarrow R_s$ |

---

## Control Unit & FSM

The main control unit (`control_unit.v`) operates as a multi-cycle finite state machine (FSM):

```
       +--------------+
       |    FETCH     |  <-- Assert enable_rom, latch PC
       +-------+------+
               |
               v
       +--------------+
       |   WAIT_MEM   |  <-- Synchronous ROM access cycle
       +-------+------+
               |
               v
       +--------------+
       |    DECODE    |  <-- Decode Opcode / Funct, assert control signals
       +-------+------+
               |
    +----------+--------------------+--------------------+
    | (ALU / I-Type)                | (Branch: BZ/BPL/BMI)| (Load / Store)
    v                               v                    v
+-------+------+            +---------------+    +-----------------+
|   EXECUTE    |            |  WAIT_BRANCH  |    | WAIT_LOAD_STORE |
+-------+------+            +-------+-------+    +--------+--------+
    |                               |                     |
    v                               |                     |
+-------+------+                    |                     |
|   WAIT_ALU   |                    |                     |
+-------+------+                    |                     |
    | (rb_done)                     | (compare_done)      | (ls_done)
    v                               v                     v
+-------+---------------------------+---------------------+
|                     ACKNOWLEDGE_RB                      |
|                   PC <= PC + 4 / Target                 |
+-----------------------------+---------------------------+
                              |
                              v
                        (Back to FETCH)
```

### States Summary

1. **`FETCH` (`4'b0000`)**: Asserts `enable_rom = 1` and provides word index from `PC[11:2]`.
2. **`WAIT_MEM` (`4'b0001`)**: Waits one clock cycle for the synchronous ROM to output the instruction word to `ir`.
3. **`DECODE` (`4'b0010`)**: Decodes `ir[31:26]` and `ir[5:0]`, setting ALU controls, register destinations, and next state branches.
4. **`EXECUTE` (`4'b0011`)**: Starts the ALU datapath by pulsing `rbExecute`.
5. **`WAIT_ALU` (`4'b0100`)**: Waits for `rb_done` handshake signal from `top_module_rb`.
6. **`WAIT_BRANCH` (`4'b0101`)**: Triggers comparison unit (`tmrb2`) and branches `pc_next` if the condition is met.
7. **`WAIT_LOAD_STORE` (`4'b1000`)**: Triggers `load_store` module and waits for memory read/write completion.
8. **`WAIT_RT` (`4'b1001`)**: Executes register-to-register transfers (`reg_transfer`).
9. **`ACKNOWLEDGE_RB` (`4'b0110`)**: Updates `PC <= PC + 4` and transitions back to `FETCH`.
10. **`DONE` (`4'b0111`)**: Reached on `HALT` instruction; halts PC advancement.

---

## Demonstration Programs

The instruction ROM (`memory_lookup.v` / `control_unit.v`) includes preloaded demonstration programs:

### 1. Booth's Multiplication Algorithm
Multiplies two signed 16/32-bit integers using arithmetic right shifts and conditional add/subtract steps:
- **Registers Used**: `R1` (Multiplicand $M$), `R2` (Multiplier $Q$), `R3` (Accumulator $A$), `R7` ($Q_{-1}$ bit), `R4` (Iteration counter $n=16$).
- **Logic**: Inspects $\{Q_0, Q_{-1}\}$ each cycle:
  - `01`: $A \leftarrow A + M$, then arithmetic shift right $\{A, Q, Q_{-1}\}$.
  - `10`: $A \leftarrow A - M$, then arithmetic shift right $\{A, Q, Q_{-1}\}$.
  - `00` / `11`: Arithmetic shift right $\{A, Q, Q_{-1}\}$.
- **Terminates**: When counter $R_4 = 0 \to$ stores final 32-bit product and calls `HALT`.

### 2. 10-Integer Insertion Sort
Sorts an array of 10 integer keys located in memory:
- **Base Address**: `R1 = ARRAY_BASE`.
- **Outer Loop ($i$)**: Increments `R2` from 1 to $N-1$.
- **Inner Loop ($j$)**: Compares key $A[i]$ with predecessors $A[j]$, shifting larger elements right and inserting the key at its sorted position.

### 3. Cumulative Summation Loop
Computes $\sum_{k=1}^{n} k$ using arithmetic and loop-back branching:
```assembly
ADDI R1, R0, #5     ; R1 = 5 (counter)
ADDI R2, R0, #0     ; R2 = 0 (accumulator)
LOOP:
ADD  R2, R2, R1     ; R2 = R2 + R1
ADDI R1, R1, #-1    ; R1 = R1 - 1
BNE  R1, R0, LOOP   ; Loop if R1 != 0
HALT
```

---

## Directory Structure

```
risc_mini_architecture/
├── makefile                         # Build, run, and GTKWave target automation
├── README.md                        # Project documentation
├── sim_1/
│   └── new/
│       └── test_bench.v             # Top-level testbench with clock, reset, & VCD dump
└── sources_1/
    └── new/
        ├── add.v                    # 1-bit Full Adder
        ├── adder_4bit.v             # 4-bit Ripple Carry Adder
        ├── add_16bit.v              # 16-bit Adder block
        ├── add_sub_32bit.v          # 32-bit Adder / Subtractor
        ├── and_4_bit.v              # 4-bit bitwise AND
        ├── and_8_bit.v              # 8-bit bitwise AND
        ├── and_16_bit.v             # 16-bit bitwise AND
        ├── and_32bit.v              # 32-bit bitwise AND
        ├── or_4_bit.v               # 4-bit bitwise OR
        ├── or_8_bit.v               # 8-bit bitwise OR
        ├── or_16_bit.v              # 16-bit bitwise OR
        ├── or_32bit.v               # 32-bit bitwise OR
        ├── xor_4_bit.v              # 4-bit bitwise XOR
        ├── xor_8_bit.v              # 8-bit bitwise XOR
        ├── xor_16_bit.v             # 16-bit bitwise XOR
        ├── xor_32bit.v              # 32-bit bitwise XOR
        ├── nor_16_bit.v             # 16-bit bitwise NOR
        ├── nor_32bit.v              # 32-bit bitwise NOR
        ├── shift_32bit.v            # 32-bit Barrel Shifter (LSL, LSR, ASR)
        ├── ham_32bit.v              # 32-bit Hamming Weight / Population Count
        ├── alu_wrapper.v            # Top-level ALU wrapper combining all functional units
        ├── register_pkg.sv          # SystemVerilog package for 32x32 register file
        ├── register_bank.v          # 32-register Register Bank module with R0=0 protection
        ├── register_transfer.v      # Register-to-register MOVE and conditional move (CMOV)
        ├── memory_pkg.sv            # SystemVerilog package for 1024x32 data memory
        ├── memory.v                 # 32-bit Data RAM
        ├── memory_lookup.v          # Synchronous Instruction ROM
        ├── load_store.v             # Load/Store Datapath execution unit
        ├── control_unit_load_store.v# Load/Store Sub-FSM Controller
        ├── top_module_rb.v          # Register Bank + ALU execution wrapper
        └── control_unit.v           # Main CPU Control Unit & Multi-Cycle FSM
```

---

## Getting Started & Simulation

### Prerequisites

To compile and simulate this project, ensure you have the following tools installed:
- **Icarus Verilog** (`iverilog` version 11.0 or newer with IEEE 1800-2012 support)
- **VVP** (Icarus Verilog runtime engine)
- **GTKWave** (Waveform viewer)

On Debian/Ubuntu-based systems:
```bash
sudo apt-get update
sudo apt-get install iverilog gtkwave
```

### Running the Simulation

A convenient `makefile` is provided in the repository root:

```bash
# Compile, run simulation, and open GTKWave waveform viewer
make run

# Remove generated binaries and VCD waveform dumps
make clean
```

Alternatively, run manually via the command line:

```bash
# 1. Compile SystemVerilog packages and Verilog sources
iverilog -g2012 -o memory_sim ./sources_1/new/*.sv ./sources_1/new/*.v ./sim_1/new/test_bench.v

# 2. Run the simulation
vvp memory_sim

# 3. View waveforms
gtkwave test_bench.vcd
```

### Waveform Analysis with GTKWave

The testbench (`test_bench.v`) automatically generates `test_bench.vcd`. Key signals to observe during simulation:

- `test_bench.clk`: Processor system clock (10 ns period).
- `test_bench.reset`: Master reset signal.
- `test_bench.cu.pc`: 32-bit Program Counter tracking instruction execution.
- `test_bench.cu.ir`: 32-bit Current Instruction Register.
- `test_bench.cu.current_state`: Current FSM state (`FETCH`, `WAIT_MEM`, `DECODE`, `EXECUTE`, etc.).
- `test_bench.cu.out`: Top-level processor output result register.
- `register_pkg.registers[1..31]`: Live values inside the register bank.
- `memory_pkg.memArray`: Live values inside the data memory array.
