# riscv-single-cycle-processor
Single-cycle RV32I RISC-V processor implemented in Verilog. Full RV32I ISA with modular datapath and comprehensive testbenches.
# Single-Cycle RV32I RISC-V Processor

A fully functional single-cycle RISC-V processor implementing the 
complete RV32I Base Integer Instruction Set, designed and verified 
in Verilog.

## Features

- Complete RV32I ISA support (40 instructions)
- All instruction formats: R, I, S, B, U, J type
- Modular datapath design
- 9-signal control unit
- Comprehensive testbenches with 50+ verified test cases
- Simulated and verified using ModelSim and iVerilog

## Supported Instructions

| Type | Instructions |
|------|-------------|
| R-type | ADD, SUB, AND, OR, XOR, SLL, SRL, SRA, SLT, SLTU |
| I-type | ADDI, ANDI, ORI, XORI, SLTI, SLTIU, SLLI, SRLI, SRAI |
| Load | LW, LH, LB, LHU, LBU |
| Store | SW, SH, SB |
| Branch | BEQ, BNE, BLT, BGE, BLTU, BGEU |
| Jump | JAL, JALR |
| Upper Imm | LUI, AUIPC |

## Architecture
```
PC → Decode → RegFile → ALU → WB → PC
                  ↑                 |
              Control Unit ←──────┘
```

### Modules

| Module | File | Description |
|--------|------|-------------|
| Top | `src/24116054_riscv.v` | Top-level processor module |
| ALU | `src/alu.v` | Arithmetic and logic unit |
| Control | `src/control_unit.v` | Control signal generator |
| Register File | `src/register_file.v` | 32×32-bit register file |
| PC | `src/pc.v` | Program counter |
| Imm Gen | `src/imm_generator.v` | Immediate value generator |
| Branch Comp | `src/branch_unit.v` | Branch comparator |

## Processor Interface
```verilog
module riscv_processor(
    input  wire        clk,
    input  wire        rst,
    output wire [31:0] imem_addr,
    input  wire [31:0] imem_data,
    output wire [31:0] dmem_addr,
    output wire [31:0] dmem_wdata,
    output wire        dmem_we,
    input  wire [31:0] dmem_rdata,
    output wire [31:0] pc_out,
    output wire [31:0] reg_write_data
);
```

## Test Results
```
========================================
RISC-V Processor Testbench
========================================
[TEST 1]  Basic Arithmetic (ADD, SUB)     PASSED
[TEST 2]  Logical Operations (AND,OR,XOR) PASSED
[TEST 3]  Immediate Operations            PASSED
[TEST 4]  Load and Store                  PASSED
[TEST 5]  Branch Equal (BEQ)              PASSED
[TEST 6]  Branch Not Equal (BNE)          PASSED
[TEST 7]  Branch Less Than (BLT)          PASSED
[TEST 8]  Loop - Sum 1 to 5               PASSED
[TEST 9]  Shift Operations                PASSED
[TEST 10] Set Less Than (SLT, SLTI)       PASSED

Passed: 10/10 — ALL TESTS PASSED
```

## How to Simulate

### Using iVerilog (recommended)
```bash
iverilog -o sim testbench/riscv_testbench.v src/*.v
vvp sim
```

### Using ModelSim
1. Create new project
2. Add all files from `src/` and `testbench/`
3. Compile All
4. Simulate → select `riscv_testbench`
5. In transcript: `run -all`

## Project Structure
```
riscv-single-cycle-processor/
├── src/           # RTL design files
├── testbench/     # Verification testbenches
├── docs/          # Architecture diagrams
└── README.md
```

## What's Next

- [ ] 5-stage pipelined implementation
- [ ] Hazard detection and forwarding unit
- [ ] Branch prediction
- [ ] Cache memory subsystem
- [ ] FPGA synthesis on ZedBoard

## Author

**Mrityunjay Srivastava**  
B.Tech ECE, 2nd Year  
IIT Roorkee  
Roll: 24116054

## Acknowledgements

Developed as part of the Computer Architecture coursework at IIT Roorkee.
