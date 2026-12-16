# RV32I Single-Cycle Processor (Verilog + Logisim)

A 32-bit RISC-V single-cycle processor written in Verilog, with a matching Logisim-evolution schematic. Every instruction is fetched, decoded, executed, and written back in one clock cycle.

![RV32I single-cycle processor](riscv.png)

*The RV32I single-cycle processor.*

## Features

- 32 general-purpose 32-bit registers (`x0` is hard-wired to zero)
- 4 KB instruction memory (1024 words) loaded from `program.hex`
- 4 KB data memory (1024 words) with byte, halfword and word access
- Separate branch comparator (signed and unsigned)
- Self-checking testbench that runs a 57-instruction test program

## Supported instructions

| Type | Instructions |
|------|--------------|
| R-type (arithmetic/logic) | `add`, `sub`, `sll`, `slt`, `sltu`, `xor`, `srl`, `sra`, `or`, `and` |
| I-type (immediate) | `addi`, `slli`, `slti`, `sltiu`, `xori`, `srli`, `srai`, `ori`, `andi` |
| Loads | `lb`, `lh`, `lw`, `lbu`, `lhu` |
| Stores | `sb`, `sh`, `sw` |
| Branches | `beq`, `bne`, `blt`, `bge`, `bltu`, `bgeu` |
| Jumps | `jal`, `jalr` |
| Upper immediate | `lui`, `auipc` |

`fence`, `ecall`, `ebreak` and CSR instructions are not implemented; unknown opcodes behave as a no-op.

## Datapath

```
          +-----+    +------+    +----------+    +---------+
  PC ---->| IMEM|--->| Ctrl |    | Reg File |    | Imm Gen |
   ^      +-----+    | Unit |    +----------+    +---------+
   |                 +------+      |      |           |
   |                               A      B          Imm
   |                               |      |---> Branch Comp (BrEq, BrLT)
   |                         Asel (A/PC)  Bsel (B/Imm)
   |                               \      /
   |                                 ALU ------> DMEM
   |                                  |           |
   +----- PCSel (PC+4 / ALU) <--------+     WBSel (MEM / ALU / PC+4) --> Reg File
```

Control signals produced by the control unit: `PCSel`, `ImmSel`, `RegWEn`, `BrUn`, `Asel`, `Bsel`, `ALUSel`, `MemRW`, `WBSel`.

## Modules

| File | Module | Description |
|------|--------|-------------|
| `riscv_top.v` | `riscv_top` | Top level. Wires all modules together and exposes `pc`, `inst`, `alu_out` and `wb` for observation. |
| `program_counter.v` | `program_counter` | 32-bit PC with asynchronous reset to `0x00000000`. Selects `PC + 4` or the ALU result (for branches and jumps). |
| `imem.v` | `imem` | Instruction ROM, 1024 words, initialised from `program.hex` with `$readmemh`. |
| `reg_file.v` | `reg_file` | 32 x 32-bit register file, two read ports, one write port on the rising clock edge. Writes to `x0` are ignored. |
| `imm_gen.v` | `imm_gen` | Builds the sign-extended immediate for I, S, B, U and J formats. |
| `branch_comp.v` | `branch_comp` | Compares `rs1` and `rs2`, giving `BrEq` and `BrLT` (signed or unsigned by `BrUn`). |
| `alu.v` | `alu` | ADD, SUB, SLL, SLT, SLTU, XOR, SRL, SRA, OR, AND, and pass-B (used by `lui`). |
| `dmem.v` | `dmem` | Data RAM, 1024 words. Sign/zero-extending byte and halfword loads, masked byte/halfword stores. |
| `control_unit.v` | `control_unit` | Decodes opcode, `funct3` and `inst[30]` into all datapath control signals, including branch-taken logic. |
| `tb_riscv_top.v` | `tb_riscv_top` | Testbench. Runs `program.hex` and checks register, memory and write-back values. |

## Repository structure

```
.
├── riscv_top.v            # top-level processor
├── program_counter.v
├── imem.v
├── reg_file.v
├── imm_gen.v
├── branch_comp.v
├── alu.v
├── dmem.v
├── control_unit.v
├── tb_riscv_top.v         # testbench
├── program.hex            # test program (machine code, one word per line)
├── Riscv32_logisim.circ   # Logisim-evolution version of the processor
└── risc.png               # processor screenshot shown at the top of this README
```

## Simulating with Icarus Verilog

Install [Icarus Verilog](https://steveicarus.github.io/iverilog/) (for example `sudo apt install iverilog` on Ubuntu, or `brew install icarus-verilog` on macOS), then run from the project folder:

```bash
iverilog -o riscv_sim.vvp *.v
vvp riscv_sim.vvp
```

Run it from the folder that holds `program.hex`, because `imem.v` loads the program by that relative path. A warning that `program.hex` has fewer words than the memory size is expected, since the rest of memory is filled with zeros.

### What the testbench checks

The test program in `program.hex` exercises every instruction group: arithmetic and logic, shifts, all load and store widths, all six branch types, `jal`, `jalr`, `lui` and `auipc`. It ends with `jal x0, 0` at address `0xE0`, which loops forever.

The testbench:

1. Resets the CPU and runs until the PC reaches `0xE0` (with a 100-cycle limit).
2. Checks the write-back value of several instructions as they execute.
3. Checks the final value of all 32 registers and two data memory words.
4. Counts any mismatch in the `errors` variable and stops the simulation with `$stop`.

The testbench does not print a pass/fail line, so inspect `errors` in your simulator (or add a `$display("errors = %0d", errors);` before `$stop`). With the files as provided, the program reaches `0xE0` after 50 cycles with `errors = 0`.

To view waveforms, add the following inside the testbench's `initial` block, then open the file in GTKWave:

```verilog
$dumpfile("riscv.vcd");
$dumpvars(0, tb_riscv_top);
```

## Running your own program

Replace the contents of `program.hex` with your own RV32I machine code, one 32-bit word per line in hexadecimal. The first word is placed at address `0x00000000`, where the PC starts after reset. You can produce the hex from assembly with an assembler such as the [Venus](https://venus.cs61c.org/) or [RARS](https://github.com/TheThirdOne/rars) simulators.

## Logisim version

`Riscv32_logisim.circ` is the same processor built as a schematic in **Logisim-evolution** (the file header says it was saved by version 5.0.0).

1. Download Logisim-evolution from <https://github.com/logisim-evolution/logisim-evolution/releases>.
2. Open it and choose **File > Open**, then select `Riscv32_logisim.circ`.
3. The `main` circuit is the full processor. Its sub-circuits are `PC1`, `IMEM`, `ImmGen`, `BranchComp`, `RegFile`, `ALU`, `DMEM`, `ControlUnit` and the adders `HA`, `FA`, `ADD4`, `ADD8` and `ADD32`.
4. The program lives in the ROM inside `IMEM`. Right-click the ROM to load a new image or edit its contents. Use the **Simulate** menu to tick the clock one step at a time or to enable continuous ticks.
