# MIPS 32-bit Pipelined Processor

5-stage pipelined MIPS processor written in Verilog, with hazard detection and data forwarding.

## Structure
- **Pipeline registers:** `IF_ID.V`, `ID_EX.V`, `EX_MEM.v`, `MEM_WB.v`
- **Datapath:** `pc.v`, `inst_mem.v`, `regs.v`, `alu.v`, `alu_control.v`, `extender.v`, `shifter.v`, `data_mem.v`, `ram.v`, muxes
- **Control:** `control.v`
- **Hazards:** `detection_hazaard.v` (hazard detection), `forwarding_unit.v` + `forwarding_mux.v` (data forwarding)
- **Top / testbench:** `top_final.v`, `test.v`

## Documentation
- [`docs/Major-Task_CSE321.pdf`](docs/Major-Task_CSE321.pdf) – project specification (CSE321: Computer Organization & Architecture, Ain Shams University, Fall 2025)
