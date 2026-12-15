# Pipelined SIMD Multimedia Unit

A 4-stage pipelined SIMD multimedia unit written in Verilog. It is a ground-up redo of an earlier VHDL design, with a cleaner architecture, a single merged ALU, and fixes for datapath mistakes in the original.

> **Status:** all modules are written and wired together in `src/top_level.v`, which lints clean. Verification with SystemVerilog UVM testbenches is in progress, starting with the ALU: its agent, environment, sequences and reference model are written, and its top-level testbench module is next. The full pipeline has not been simulated yet. See [Verification Plan](#verification-plan) and [Status](#status).

## Overview

The unit runs packed (SIMD) operations on 128-bit registers. Instructions are 25 bits wide and are fetched from an on-chip instruction buffer, then pass through four stages: **Instruction Fetch → Instruction Decode → Execute → Write Back**. A forwarding unit sends the Write Back result straight to the Execute stage to resolve read-after-write hazards. There are three instruction formats:

- **Load immediate (LI):** writes a 16-bit immediate into one of the eight 16-bit fields of `rd`, leaving the other fields unchanged
- **R4:** signed multiply-add / multiply-subtract with saturation, `rd = rs1 ± rs2 × rs3`
- **R3:** two-operand SIMD operations (arithmetic, logic, counting, shifts and rotates)

## Architecture

```
   Instruction        Instruction        Execute            Write Back
   Fetch              Decode
 +-------------+    +-------------+    +---------------+    +-------------+
 | Instruction |    |  Register   |    |  Forwarding   |    |  Register   |
 |   Buffer    |-+->|    File     |-+->|  muxes + ALU  |-+->| File write  |
 | 64 x 25-bit | |  |  (read)     | |  |               | |  |             |
 +-------------+ |  +-------------+ |  +---------------+ |  +-------------+
               IF/ID              ID/EX        ^       EX/WB      |
                                               |                  |
                                     +-------------------+        |
                                     |  Forwarding Unit  |<-------+
                                     +-------------------+
```

The full block diagram is in [`docs/NEW Pipelined_Multimedia_Unit_Design.drawio`](docs/NEW%20Pipelined_Multimedia_Unit_Design.drawio). In the diagram's signal names, an `-i` suffix means a register *index* (e.g. `rs1i`) and `-v` means the register's *value*.

### Modules

| Module | File | Description |
|---|---|---|
| `instr_buffer` | `src/instr_buffer.v` | 64 × 25-bit instruction memory loaded from `program.hex` at simulation start. 6-bit PC that issues one instruction per cycle and is cleared on reset. |
| `register_file` | `src/register_file.v` | 32 × 128-bit registers. Reads `rs1`, `rs2`, `rs3` and `rd` combinationally in ID, writes on the clock edge in WB when `regWrt` is set, and clears every register on reset. Outputs `rd_index_ID` (the destination index in ID) and takes `rd_index_WB` (the destination index in WB). |
| `multimedia_alu` | `src/multimedia_alu.v` | Single combinational ALU for LI, R3 and R4. Holds the forwarding muxes that pick between the register-file value and the forwarded result for each source operand. Sets `regWrt` low for NOP. |
| `fwd_unit` | `src/fwd_unit.v` | Compares the WB destination index with the EX source indices (`rs1i`/`rs2i`/`rs3i`) and raises `fwd_sel1..3` when a match is about to be written. |
| `IF_ID`, `ID_EX`, `EX_WB` | `src/IF_ID.v`, `src/ID_EX.v`, `src/EX_WB.v` | Pipeline latches. `ID_EX` carries the operand values, `rd`, the instruction, and the destination and source indices. `EX_WB` carries the result, `regWrt` and the destination index. |
| `top_level` | `src/top_level.v` | Top-level integration. Instantiates and wires every stage; `clk` and `reset` are its only inputs. Wires are named `STAGE_signal` (e.g. `EX_rs1`, `WB_result`). |

Each file holds exactly one module and is named after it, so tools that look up modules by file name (such as editor linters) can find them.

### Design changes from the original VHDL version

- **Merged ALU.** The original had separate entities for R3, R4 and LI. They are now one ALU that picks the operation from the opcode, which removes duplicated logic.
- **Load immediate through the normal datapath.** LI used to be a separate entity outside the register file. Now the ALU builds the new `rd` value (old `rd` with one 16-bit field replaced) and it goes through the normal write-back path. That is why `rd`'s value and index travel down the pipeline.
- **Forwarding unit added**, with the operand muxes in the Execute stage.
- **Datapath corrections** to the original block diagram.

## Instruction Set

All instructions are 25 bits. `rd` is always `instr[4:0]`.

### Encoding

| Format | [24] | [23] | [22:21] | [20] | [19:15] | [14:10] | [9:5] | [4:0] |
|---|---|---|---|---|---|---|---|---|
| LI | `0` | index[2] | index[1:0] | imm[15] | imm[14:10] | imm[9:5] | imm[4:0] | rd |
| R4 | `1` | `0` | op[2:1] | op[0] | rs3 | rs2 | rs1 | rd |
| R3 | `1` | `1` | opcode[7:6] | opcode[5] | opcode[4:0] | rs2 | rs1 | rd |

- **LI:** `index = instr[23:21]` picks the 16-bit field, `imm = instr[20:5]`
- **R4:** `op = instr[22:20]` = {long, subtract, high}
- **R3:** `opcode = instr[22:15]`; only `opcode[3:0]` is decoded

### R4 operations

| Bit | Meaning when 0 | Meaning when 1 |
|---|---|---|
| `op[2]` long | 16-bit multiplicands, four 32-bit lanes | 32-bit multiplicands, two 64-bit lanes |
| `op[1]` sub | `rs1 + rs2 × rs3` | `rs1 − rs2 × rs3` |
| `op[0]` high | uses the low half of each lane of rs2/rs3 | uses the high half of each lane of rs2/rs3 |

Results saturate to the most positive or most negative value of the lane.

### R3 operations (`opcode[3:0]`)

| Code | Mnemonic | Operation |
|---|---|---|
| 0 | `NOP` | No operation (no register write) |
| 1 | `ABSDB` | Absolute difference of unsigned bytes (16 lanes) |
| 2 | `AU` | Add word, unsigned (4 × 32-bit) |
| 3 | `CNT1W` | Count ones in each word |
| 4 | `AHS` | Add halfword, saturated (8 × 16-bit, signed) |
| 5 | `AND` | Bitwise AND |
| 6 | `BCW` | Broadcast the low word of rs1 to all four words |
| 7 | `MAXWS` | Maximum signed word |
| 8 | `MINWS` | Minimum signed word |
| 9 | `MLHU` | Multiply low halfwords, unsigned (16 × 16 → 32 per word) |
| 10 | `MLHCU` | Multiply low halfwords by the 5-bit constant in the rs2 field, unsigned |
| 11 | `OR` | Bitwise OR |
| 12 | `CNTLZ` | Count leading zeros in each word |
| 13 | `ROTW` | Rotate each word of rs1 right by the low 5 bits of the matching word of rs2 |
| 14 | `SFWU` | Subtract word, unsigned: `rs2 − rs1` |
| 15 | `SFHS` | Subtract halfword, saturated: `rs2 − rs1` (8 × 16-bit, signed) |

## Getting Started

### Prerequisites

- [Verilator](https://www.veripool.org/verilator/) 5.x with `--binary` / timing support (developed with 5.052; the sources use SystemVerilog-style `for (int i ...)` loops)
- The [Accellera UVM library](https://www.accellera.org/downloads/standards/uvm) (1800.2-2020), compiled under Verilator with `+define+UVM_NO_DPI`
- The `z3` SMT solver, which Verilator needs for constrained `randomize()`
- *(optional)* [GTKWave](https://gtkwave.sourceforge.net/) to view waveforms. Waveform dumping is not set up in the UVM flow yet.

### Build and simulate

```bash
make run                                  # build and run the ALU UVM testbench (alu_base_test)
make run UVM_TESTNAME=<test>              # run a different test
make clean                                # remove obj_dir/
```

`make build` compiles the UVM package, the shared and ALU testbench packages, `src/multimedia_alu.v` and `tb/alu/alu_tb_top.sv` into `obj_dir/sim`. `make run` then runs it with `+UVM_TESTNAME`. In VS Code, the default build task (`sim`) runs `make run`.

- The Makefile expects Verilator at `~/tools/verilator-5.052/bin/verilator`. The UVM source path is `UVM_HOME`, which defaults to `~/tools/uvm/1800.2-2020.3.2/src` and can be overridden: `make run UVM_HOME=/path/to/uvm/src`.
- A build compiles all of UVM and takes a few minutes. It uses `-j 4` to limit memory use.

> The ALU testbench top (`tb/alu/alu_tb_top.sv`) is still being written, so `make run` does not complete yet. To lint the design on its own:
>
> ```bash
> verilator --lint-only -Wall -Wno-EOFNEWLINE -Wno-UNUSEDSIGNAL -Wno-BLKSEQ --top-module top_level src/*.v
> ```

### Programs

`instr_buffer` reads `program.hex` from the directory the simulation runs in: one hex instruction per line, up to 64 instructions. Only the low 25 bits of each value are used, and lines that don't parse are skipped.

## Verification Plan

> **In progress.** The ALU testbench is being written; the other testbenches are planned.

Every module will get a **SystemVerilog UVM testbench**, simulated with Verilator and the Accellera UVM library. Each testbench follows the standard UVM structure:

- **Interface:** the bundle of DUT pins that the testbench classes drive and sample
- **Agent:** a sequencer, a driver (drives the pins) and a monitor (samples the pins)
- **Sequences:** constrained-random stimulus plus directed corner cases (saturation, wrap-around, hazards)
- **Scoreboard:** a reference model written **from the instruction set spec in this README, not from the RTL**, that predicts each output and flags mismatches
- **Tests:** select which sequences run, chosen at run time with `+UVM_TESTNAME`

### Testbench layout

Each testbench lives in its own folder under `tb/` and builds into its own simulation:

| File | Contents |
|---|---|
| `tb/common/simd_isa_pkg.sv` | Shared ISA definitions (such as the R3 opcode enum), imported by every testbench that decodes instructions |
| `tb/<module>/<module>_if.sv` | Interface: the DUT's pins, plus a testbench-only `valid` flag |
| `tb/<module>/<module>_agent_pkg.sv` | Transaction, sequences, sequencer, driver, monitor and agent: everything that drives and watches the pins, so the agent can be reused passively in the full-pipeline testbench |
| `tb/<module>/<module>_env_pkg.sv` | Scoreboard with the reference model, environment, and tests |
| `tb/<module>/<module>_tb_top.sv` | Top module: clock, DUT instance, `uvm_config_db` setup and `run_test()` |

Packages are compiled in dependency order: `uvm_pkg`, then `simd_isa_pkg`, then the interface, the agent package, the env package, the DUT and the top module.

### Per-module plan

| DUT | Kind | What the testbench checks |
|---|---|---|
| `multimedia_alu` | Combinational | Every LI, R3 and R4 operation against a reference model, including saturation and the forwarding muxes |
| `fwd_unit` | Combinational | `fwd_sel1..3` raised exactly when `regWrt` is set and the WB index matches an EX source index |
| `IF_ID`, `ID_EX`, `EX_WB` | Sequential | Each output equals the input from the previous clock edge; behavior before the first edge and after reset |
| `register_file` | Combinational read, clocked write | Reads and writes against a shadow copy of the 32 registers; reset clears all; same-cycle write/read bypass for each format |
| `instr_buffer` | Sequential | Instructions come out in `program.hex` order, one per cycle, wrapping from 63 to 0, and restart from address 0 after reset |
| `top_level` | Full pipeline | Random and targeted programs are loaded into the instruction buffer; every register write-back is compared with an in-order instruction-set model, which checks forwarding and hazards end to end |

The unit testbenches come first, starting with the ALU. The full-pipeline testbench reuses the ALU reference model, and it is expected to expose the open integration fixes listed under [Status](#status).

### Build notes

- UVM builds compile the UVM package with `+define+UVM_NO_DPI` under Verilator. The Makefile currently builds the ALU testbench; it will take a testbench name as more testbenches are added.
- Coverage (`verilator --coverage`) can later show which instructions and corner cases the random tests have reached.

## Repository Structure

```
.
├── src/
│   ├── instr_buffer.v         # IF: instruction memory + PC
│   ├── IF_ID.v                # IF/ID pipeline register
│   ├── register_file.v        # ID read / WB write
│   ├── ID_EX.v                # ID/EX pipeline register
│   ├── multimedia_alu.v       # EX: merged ALU + forwarding muxes
│   ├── fwd_unit.v             # EX: WB -> EX forwarding select logic
│   ├── EX_WB.v                # EX/WB pipeline register
│   └── top_level.v            # top-level integration
├── tb/                        # UVM testbenches
│   ├── common/
│   │   └── simd_isa_pkg.sv    # shared ISA definitions
│   └── alu/                   # multimedia_alu testbench (in progress)
│       ├── alu_if.sv
│       ├── alu_agent_pkg.sv
│       ├── alu_env_pkg.sv
│       └── alu_tb_top.sv
├── docs/                      # draw.io block diagram
├── Makefile                   # Verilator + UVM build and run
└── README.md
```

## Status

- [x] Redesign planned and block diagram updated (including the forwarding unit)
- [x] Instruction buffer
- [x] Register file
- [x] Multimedia ALU, with all LI, R3 and R4 operations written
- [x] Forwarding unit
- [x] Pipeline registers
- [x] Top-level wiring (`src/top_level.v`), lint clean
- [ ] Integration fixes: LI reading old `rd`, R3 reads using the write-first bypass, forwarding `rd`, pipeline register reset and bubbles
- [x] UVM toolchain (Verilator 5.052, Accellera UVM 1800.2-2020, `z3`) and Makefile build/run targets
- [x] Testbench layout: per-module folders, shared `simd_isa_pkg`, separate agent and env packages
- [ ] UVM testbench: `multimedia_alu`
  - [x] Interface, transaction, sequences (LI, R3, R4, AHS saturation), driver, monitor, agent
  - [x] Scoreboard with a reference model for all LI, R3 and R4 operations, and an environment and base test
  - [ ] Top-level testbench module (`alu_tb_top.sv`): DUT instance, `uvm_config_db`, `run_test()`
  - [ ] First passing run, plus a deliberately broken model to confirm the checks can fail
  - [ ] Directed R4 corner cases (overflow, underflow, −32768 × −32768, exact limits)
- [ ] UVM testbench: `fwd_unit`
- [ ] UVM testbenches: pipeline registers (`IF_ID`, `ID_EX`, `EX_WB`)
- [ ] UVM testbench: `register_file`
- [ ] UVM testbench: `instr_buffer`
- [ ] UVM full-pipeline testbench for `top_level`, with random and targeted test programs, reusing the ALU reference model
- [ ] Functional coverage of all instructions and corner cases

## Background

Originally built for **ESE 345** at Stony Brook University in VHDL, then reimplemented in Verilog to improve the design and fix architectural mistakes.

## AI Usage

Claude was/is used for debugging linting errors, debugging verilog syntax errors, updating readme, learning UVM, and optimization of verilog. Claude was not used in designing, diagraming, or managing the project. As the project is aimed for learning and showcasing design skills, I've limited AI usage to strictly debugging, grunt work, and education for this project.   

## Author

Felix Nie
