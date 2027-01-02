# MIPS 32-bit Pipelined Processor

5-stage pipelined MIPS processor written in Verilog, with hazard detection and data forwarding.

## Structure
- **Pipeline registers:** `IF_ID.V`, `ID_EX.V`, `EX_MEM.v`, `MEM_WB.v`
- **Datapath:** `pc.v`, `inst_mem.v`, `regs.v`, `alu.v`, `alu_control.v`, `extender.v`, `shifter.v`, `data_mem.v`, `ram.v`, muxes
- **Control:** `control.v`
- **Hazards:** `detection_hazaard.v` (hazard detection), `forwarding_unit.v` + `forwarding_mux.v` (data forwarding)
- **Top / testbenches:** `top_final.v`, `test.v` (directed program), `test_random.v` (self-checking random programs)

## Verification
- The directed program in `inst_mem.v` gives the expected registers and memory.
- 2,000 random programs match an instruction-level reference model in all 32 registers and 256 data-memory words.

## Running (Icarus Verilog)
```
SRC="top_final.v IF_ID.V ID_EX.V EX_MEM.v MEM_WB.v control.v alu_control.v alu.v regs.v inst_mem.v data_mem.v extender.v mux2_1.v forwarding_mux.v forwarding_unit.v detection_hazaard.v"
iverilog -g2012 -s tb_15 -o sim $SRC test.v && vvp sim
iverilog -g2012 -s tb_random -o sim $SRC test_random.v && vvp sim
```

## Documentation
- [`docs/MIPS_Pipelined_Processor_Report.pdf`](docs/MIPS_Pipelined_Processor_Report.pdf) – project report
- [`docs/Major-Task_CSE321.pdf`](docs/Major-Task_CSE321.pdf) – project specification (CSE321: Computer Organization & Architecture, Ain Shams University, Fall 2025)
