# Five-stage pipelined CPU | VHDL

This is my fork of [our team’s repository](https://github.com/abdulrhman-dev/arch-pipelined-cpu). I tested our team’s 32-bit RISC processor. The project includes a 26-instruction set, hardware interrupts and a custom assembler.

Compare [the annotated test cases](Test%20Cases.txt) with [the CPU](cpu.vhd). To follow a dependency between consecutive instructions, look at [hazard detection](Hazard%20Detection%20Unit.vhd) and [forwarding](Forward%20unit.vhd).

## Team documentation

# Pipelined RISC CPU — VHDL Implementation

A fully functional **5-stage pipelined RISC processor** designed and implemented in VHDL, featuring a custom 27-instruction ISA, hardware hazard detection, data forwarding, a hardware/software interrupt system, and a Python-based assembler.

![Pipelined RISC CPU](https://github.com/user-attachments/assets/5b6884cc-6367-4962-9ce0-3c7939ae9bb8)

---

## Table of Contents

1. [Project Overview](#project-overview)
2. [Architecture](#architecture)
   - [Pipeline Stages](#pipeline-stages)
   - [Top-Level Components](#top-level-components)
3. [Instruction Set Architecture (ISA)](#instruction-set-architecture-isa)
   - [Instruction Encoding](#instruction-encoding)
   - [Interrupt Vectors](#interrupt-vectors)
4. [Hazard Handling](#hazard-handling)
   - [Data Hazards & Forwarding](#data-hazards--forwarding)
   - [Load-Use Hazard](#load-use-hazard)
   - [Structural Hazard](#structural-hazard)
   - [Control Hazards & Branch Flushing](#control-hazards--branch-flushing)
   - [SWAP Instruction Stall](#swap-instruction-stall)
   - [HLT & Interrupt Stalls](#hlt--interrupt-stalls)
5. [File Structure](#file-structure)
6. [Getting Started](#getting-started)
   - [Assembler](#assembler)
   - [ModelSim Simulation](#modelsim-simulation)
7. [Sample Programs](#sample-programs)
8. [CV / Project Description](#cv--project-description)

---

## Project Overview

This project implements a **32-bit pipelined RISC CPU** from scratch entirely in VHDL. The processor:

- Executes instructions in a **5-stage pipeline**: Fetch → Decode → Execute → Memory → Write-Back
- Supports **8 general-purpose 32-bit registers** (R0–R7; R0 is hardwired to zero)
- Uses an **18-bit address space** (up to 2¹⁸ = 262,144 32-bit words of unified instruction/data memory)
- Implements a **Stack Pointer (SP)** initialized to the top of the address space
- Handles **data hazards** via a multi-path forwarding network (EX→EX, MEM→EX, and SWAP-aware paths)
- Detects and stalls on **load-use, structural, and control hazards**
- Supports **three software interrupts** (INT0/INT1/INT2) and one **hardware interrupt** (external `int_signal` pin)
- Includes a **Python assembler** that translates assembly source files to ModelSim `.mem` files

---

## Architecture

### Pipeline Stages

```
┌───────────┐   ┌───────────┐   ┌───────────┐   ┌───────────┐   ┌───────────┐
│  FETCH    │──▶│  DECODE   │──▶│  EXECUTE  │──▶│  MEMORY   │──▶│ WRITE-BACK│
│           │   │           │   │           │   │           │   │           │
│ PC + Mem  │   │ RegFile   │   │ ALU       │   │ Data Mem  │   │ RegFile   │
│ Instruction│  │ ControlUnit│  │ FlagsReg  │   │ SP update │   │ write-back│
│ Fetch     │   │ Immediates│   │ Branch    │   │ OUT port  │   │ SWAP 2nd  │
└───────────┘   └───────────┘   └───────────┘   └───────────┘   └───────────┘
     IF/ID             ID/EX            EX/MEM          MEM/WB
   pipeline reg      pipeline reg     pipeline reg    pipeline reg
```

| Stage        | Key Actions |
|--------------|-------------|
| **Fetch**    | PC increment, instruction read from unified memory |
| **Decode**   | Register file read, control signal generation, immediate sign-extension |
| **Execute**  | ALU operation, flag update, branch address computation, branch taken/not-taken decision |
| **Memory**   | Data memory read/write, SP update, OUT port write, interrupt vector handling |
| **Write-Back** | Register file write, SWAP second-cycle write |

### Top-Level Components

| File | Entity | Description |
|------|--------|-------------|
| `cpu.vhd` | `cpu` | Top-level structural entity wiring all components |
| `ALU.vhd` | `ALU` | 33-bit ALU (extra MSB captures carry); 9 operations |
| `ALU_Control.vhd` | `ALU_Control` | Maps 5-bit opcode → 4-bit ALU select + `Modify_flags` |
| `ControlUnit.vhd` | `ControlUnit` | Decodes opcode into full control word (18+ signals) |
| `RegisterFile.vhd` | `RegisterFile` | 8 × 32-bit registers; async read, sync write (falling edge) |
| `Memory.vhd` | `ID_Memory` | 18-bit address, 32-bit data unified memory; sync write (falling edge) |
| `PC.vhd` | `PC` | 32-bit program counter; loads start address on reset falling edge |
| `SP.vhd` | `SP` | 32-bit stack pointer; initialized to `(2¹⁸ − 1)` |
| `FlagsRegister.vhd` | `FlagsRegister` | 3 flags: Zero (Z), Negative (N), Carry (C); RTI restores flags from memory |
| `IF_ID_REG.vhd` | `IF_ID_REG` | IF→ID pipeline register with flush (inserts NOP) and write-enable |
| `ID_EX_REG.vhd` | `ID_EX_REG` | ID→EX pipeline register with flush and write-enable |
| `EX_MEM_REG.vhd` | `EX_MEM_REG` | EX→MEM pipeline register with flush and write-enable |
| `MEM_WB_REG.vhd` | `MEM_WB_REG` | MEM→WB pipeline register with write-enable |
| `Forward unit.vhd` | `ForwardingUnit` | Generates `Forward1`/`Forward2` selects for operand muxes |
| `Hazard Detection Unit.vhd` | `hazarddetection` | Generates stall signals for all pipeline registers and the PC |
| `Flushing Unit.vhd` | `FlushingUnit` | Generates flush signals for IF, ID, and EX stages |
| `The_Almighty_STD_PUSH_Forward_Unit.vhd` | `STD_PUSH_Forward_Unit` | Dedicated forwarding for the STD/PUSH store-data path |
| `StageSelector.vhd` | `StageSelector` | Alternating register used for SWAP two-cycle write |
| `OutRegister.vhd` | `OutRegister` | Holds the last value written to the `out_port` |
| `debug_instruction.vhd` | `debug_instruction` | Simulation-only helper that displays readable instruction names per stage |

---

## Instruction Set Architecture (ISA)

The CPU supports **27 distinct instructions** encoded in a **5-bit opcode**.

### Instruction Table

| Category | Mnemonic | Opcode | Operation |
|----------|----------|--------|-----------|
| **Arithmetic** | `ADD Rd, Rs, Rt` | `00000` | Rd ← Rs + Rt |
| | `SUB Rd, Rs, Rt` | `00001` | Rd ← Rs − Rt |
| | `AND Rd, Rs, Rt` | `00010` | Rd ← Rs AND Rt |
| | `NOT Rt` | `00100` | Rt ← NOT Rt |
| | `INC Rt` | `00110` | Rt ← Rt + 1 |
| | `IADD Rd, Rs, Imm` | `00111` | Rd ← Rs + Imm (32-bit immediate in next word) |
| **Data Move** | `MOV Rd, Rs` | `00101` | Rd ← Rs |
| | `SWAP Rs, Rt` | `00011` | Rs ↔ Rt (2-cycle write) |
| | `LDM Rd, Imm` | `01010` | Rd ← Imm (32-bit immediate in next word) |
| **Memory** | `LDD Rd, Offset(Rs)` | `01000` | Rd ← Mem[Rs + Offset] |
| | `STD Rs, Offset(Rd)` | `01001` | Mem[Rd + Offset] ← Rs |
| **Stack** | `PUSH Rs` | `01011` | SP−−; Mem[SP] ← Rs |
| | `POP Rd` | `01100` | Rd ← Mem[SP]; SP++ |
| **I/O** | `IN Rd` | `01110` | Rd ← in_port |
| | `OUT Rs` | `01101` | out_port ← Rs |
| **Branch** | `JZ target` | `01111` | PC ← target if Z=1; clears Z flag |
| | `JN target` | `10000` | PC ← target if N=1; clears N flag |
| | `JC target` | `10001` | PC ← target if C=1; clears C flag |
| | `JMP target` | `10010` | PC ← target (unconditional) |
| **Subroutine** | `CALL target` | `10011` | SP−−; Mem[SP] ← PC+1; PC ← target |
| | `RET` | `11010` | PC ← Mem[SP]; SP++ |
| **Interrupt** | `INT 0` | `10101` | Push PC+flags; PC ← IVT[2] |
| | `INT 1` | `10110` | Push PC+flags; PC ← IVT[3] |
| | `INT 2` | `10111` | Push PC+flags; PC ← IVT[1] (shares hardware interrupt vector) |
| | `RTI` | `10100` | Restore PC+flags; return from interrupt |
| **Special** | `SETC` | `11001` | C ← 1 |
| | `HLT` | `11000` | Halt (freeze PC and fetch) |
| | `NOP` | `11011` | No operation |

### Instruction Encoding

Every instruction occupies **one 32-bit word**. Instructions that require an immediate value (IADD, LDM, LDD, STD, JZ, JN, JC, JMP, CALL) use an additional consecutive 32-bit word to hold the full 32-bit immediate/address.

```
Bits [31:27] → Opcode (5 bits)
Bits [26:24] → Source register 1 (Rs)
Bits [23:21] → Source register 2 / Rt
Bits [20:18] → Destination register (Rd)
Bits [17:0]  → Unused / zero-padded
```

### Interrupt Vectors

Memory words 0–3 are reserved for interrupt vectors:

| Address | Purpose |
|---------|---------|
| `0x00000` | Reset / Start address |
| `0x00001` | Hardware interrupt handler address |
| `0x00002` | INT0 handler address |
| `0x00003` | INT1 handler address |

---

## Hazard Handling

This was the most complex part of the design. Below is a detailed account of every hazard type and how it was resolved.

### Data Hazards & Forwarding

When a later instruction needs the result of an earlier instruction that has not yet written back to the register file, the **Forwarding Unit** (`Forward unit.vhd`) detects the dependency and routes the result directly through a multiplexer.

**Two main forwarding paths:**

| Forward signal | Source | Destination |
|----------------|--------|-------------|
| `Forward1` (Rs operand) | EX/MEM ALU result (`001`) or MEM/WB result (`010`) | ALU operand 1 |
| `Forward2` (Rt operand) | EX/MEM ALU result (`001`) or MEM/WB result (`010`) | ALU operand 2 |

**Priority:** EX-stage forwarding always takes precedence over MEM-stage forwarding, since EX produces the most recent value.

**SWAP-aware forwarding:** Because `SWAP` writes *both* Rs and Rt but the first write targets Rd (which is Rt's slot) and a second write happens one cycle later, the forwarding unit carries extra `EX_MEM_IsSwap`/`MEM_WB_IsSwap` signals and compares the *original Rs* address from those stages against the current instruction's operands. This prevents a downstream instruction from reading a stale value after a SWAP.

**STD/PUSH dedicated unit:** The `STD` and `PUSH` instructions need to *store* a register value (not use it as an ALU operand). Their data path bypasses the normal operand muxes, so a separate `STD_PUSH_Forward_Unit` (`The_Almighty_STD_PUSH_Forward_Unit.vhd`) was created to forward the correct store data, again with SWAP awareness.

### Load-Use Hazard

When an instruction immediately following an `LDD` or `POP` reads the loaded register:

1. The hazard detection unit stalls the PC and IF/ID register for **one cycle** (sets `memory_read_hazard`).
2. The stall inserts a bubble into the ID/EX register.
3. After one cycle the loaded value is available via MEM→EX forwarding.

The detection logic distinguishes three groups by which register the instruction reads:

| Group | Instructions | Hazard condition |
|-------|-------------|-----------------|
| 1 | ADD, SUB, AND, SWAP, STD | `ID_EX_Rt = IF_ID_Rs` OR `ID_EX_Rt = IF_ID_Rt` |
| 2 | NOT, INC, PUSH, OUT | `ID_EX_Rt = IF_ID_Rt` |
| 3 | MOV, IADD, LDD | `ID_EX_Rt = IF_ID_Rs` |

### Structural Hazard

The unified instruction/data memory cannot serve both an instruction fetch *and* a data access in the same cycle. When a memory instruction is in the MEM stage (`EX_MEM_MemoryRead = 1` or `EX_MEM_MemoryWrite = 1`), the hazard detection unit freezes the PC and IF/ID register for one cycle, letting the memory access complete before the next fetch proceeds.

### Control Hazards & Branch Flushing

Branches are resolved in the **Execute** stage. Before the result is known, up to two instructions have already entered the pipeline. The flushing unit manages three flush signals:

| Signal | Trigger | Effect |
|--------|---------|--------|
| `flush_if_stage` | Branch/jump taken, or memory redirect | Inserts NOP into IF/ID |
| `flush_id_stage` | Load-use hazard, or memory + branch overlap | Inserts NOP into ID/EX |
| `flush_ex_stage` | Memory-stage redirect with in-flight branch | Inserts NOP into EX/MEM |

A critical implementation challenge was **overlapping hazards**: a branch in the EX stage while a memory access stall is also active. Naïve flush logic would incorrectly double-flush and corrupt the pipeline. The flushing conditions were carefully gated with `memory_use_hazard` to distinguish these cases.

### SWAP Instruction Stall

`SWAP Rs, Rt` exchanges two registers. Because the register file has only one write port, the swap requires **two write cycles**:

1. Cycle 1 (Write-Back): Write the saved Rs value to Rt.
2. Cycle 2 (Write-Back, next clock): Write the saved Rt value to Rs.

A `StageSelector` component alternates between the two writes. While SWAP is executing, the hazard detection unit issues a full pipeline stall (`swap_stall`) to prevent any subsequent instruction from reading stale values before both writes complete.

### HLT & Interrupt Stalls

- **HLT:** When `HLT` is decoded, `HltFreeze` freezes the PC and IF/ID register, halting instruction fetch without flushing the rest of the pipeline.
- **Hardware interrupt (`int_signal`):** Detected in the Fetch stage. The pipeline is stalled for several cycles while the interrupt handler address is looked up and the PC + flags are saved to the stack. The `int_stall` signal freezes PC, IF/ID, ID/EX, and EX/MEM while MEM/WB continues draining.
- **Software interrupts (INT0/INT1/INT2):** Treated as normal instructions that trigger a CALL-like sequence with flag saving, indexed via the interrupt vector table.
- **RTI:** Restores the saved flags from memory using the `FlagsRegister`'s `EX_MEM_IsRTI` input.

---

## File Structure

```
arch-pipelined-cpu/
│
├── cpu.vhd                              # Top-level CPU entity (structural)
│
├── ALU.vhd                              # Arithmetic Logic Unit
├── ALU_Control.vhd                      # Opcode → ALU select decoder
├── ControlUnit.vhd                      # Main control signal generator
├── RegisterFile.vhd                     # 8×32-bit register file
├── Memory.vhd                           # Unified instruction/data memory
├── PC.vhd                               # 32-bit program counter
├── SP.vhd                               # 32-bit stack pointer
├── FlagsRegister.vhd                    # Z/N/C flags register
├── OutRegister.vhd                      # Output port register
├── StageSelector.vhd                    # SWAP two-cycle write selector
├── debug_instruction.vhd                # Simulation debug helper
│
├── IF_ID_REG.vhd                        # IF/ID pipeline register
├── ID_EX_REG.vhd                        # ID/EX pipeline register
├── EX_MEM_REG.vhd                       # EX/MEM pipeline register
├── MEM_WB_REG.vhd                       # MEM/WB pipeline register
│
├── Forward unit.vhd                     # Main forwarding unit
├── The_Almighty_STD_PUSH_Forward_Unit.vhd  # STD/PUSH forwarding unit
├── Hazard Detection Unit.vhd            # Stall logic
├── Flushing Unit.vhd                    # Flush logic
│
├── scripts/
│   ├── assembler.py                     # Python assembler (ASM → .mem)
│   ├── assembler_disc.py                # Alternate assembler variant
│   ├── assembler_old.py                 # Legacy assembler
│   ├── Branch.asm                       # Branch/interrupt test program
│   ├── BranchPrediction.asm             # Branch prediction test
│   ├── Memory.asm                       # Memory access test
│   ├── OneOperand.asm                   # Single-operand instruction tests
│   └── TwoOperand.asm                   # Two-operand instruction tests
│
├── run_example.do                       # ModelSim setup & wave script
├── branch.do                            # ModelSim branch/interrupt test script
├── Notes.txt                            # Assembler usage notes
└── Test Cases.txt                       # Annotated test programs with expected results
```

---

## Getting Started

### Prerequisites

- **ModelSim** or **QuestaSim** (Intel/Mentor) for VHDL simulation
- **Python 3.10+** for the assembler

### Assembler

The Python assembler converts `.asm` source files into ModelSim-compatible `.mem` files.

```bash
python scripts/assembler.py <input.asm> <output.mem>
```

**Example:**
```bash
python scripts/assembler.py scripts/Branch.asm scripts/out.mem
```

**Assembly syntax:**

```asm
# Comment lines start with #
# Directives set memory layout:
.ORG <hex_address>     # Set current address
# Labels:
loop: ADD R1, R1, R2   # Defines label 'loop' at current address
# Instructions follow normal register naming R0–R7
ADD  Rd, Rs, Rt        # Rd = Rs + Rt
IADD Rd, Rs, Imm       # Rd = Rs + Imm (integer immediate)
LDD  Rd, Offset(Rs)    # Rd = Mem[Rs + Offset]
STD  Rs, Offset(Rd)    # Mem[Rd + Offset] = Rs
CALL label             # Call subroutine
RET                    # Return from subroutine
INT 0                  # Software interrupt 0
```

The generated `.mem` file uses ModelSim's memory initialization format and can be loaded directly with `mem load`.

### ModelSim Simulation

1. **Compile** all `.vhd` files into a ModelSim project library.
2. **Start simulation** of the `cpu` entity.
3. **Load the wave script** (configures all visible signals):
   ```tcl
   do run_example.do
   ```
4. **Update the memory path** in the `.do` file to match your local directory:
   ```tcl
   mem load -i "path/to/scripts/out.mem" /cpu/id_memory_inst/mem
   mem load -i "path/to/scripts/reg.mem" /cpu/registerfile_inst/registers
   ```
5. **Run** the simulation; observe pipeline stage instructions and register values in the wave viewer.

> **Tip:** The `debug_instruction_inst` signals in the wave viewer display the human-readable instruction name (e.g., `ADD_INST`, `JZ_INST`) passing through each pipeline stage, making it easy to trace execution.
---

## Sample Programs

The `Test Cases.txt` file contains over 30 annotated test programs with expected register and memory values. Here are a few highlights:

### Factorial of 4

```asm
IADD R1, R0, 4       ; n = 4
IADD R2, R0, 1       ; result = 1
IADD R3, R0, 2       ; multiplier = 2
fact_loop:
  SUB  R6, R3, R1
  JN   do_mult
  JZ   do_mult
  JMP  done
do_mult:
  ; multiply R2 by R3
  ...
  INC  R3
  JMP  fact_loop
done:
  OUT R2              ; Output: 24
  HLT
```

### GCD of 48 and 18

```asm
IADD R1, R0, 48
IADD R2, R0, 18
gcd_loop:
  SUB R3, R1, R2
  JZ  done
  JN  swap
  IADD R1, R3, 0
  JMP gcd_loop
swap:
  SUB  R4, R2, R1
  IADD R2, R1, 0
  IADD R1, R4, 0
  JMP  gcd_loop
done:
  OUT R1              ; Output: 6
  HLT
```

### Deeply Nested Function Calls

`Test Cases.txt` includes a 15-function deep-call chain test that validates correct CALL/RET stack behavior with forwarding, verifying that the stack pointer is correctly managed even with multiple consecutive `CALL` and `RET` instructions.
