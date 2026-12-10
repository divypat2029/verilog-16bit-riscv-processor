# 16-Bit 5-Stage Pipelined RISC Processor Core (Verilog HDL)

A clean, modular **16-bit 5-stage pipelined RISC processor core** designed in synthesizable Verilog HDL and functionally verified using **ModelSim (Intel FPGA Edition)**. The processor implements classic RISC pipeline stages (`IF`, `ID`, `EX`, `MEM`, `WB`), full `EX/MEM` and `MEM/WB` data forwarding, automatic load-use hazard stalling, and control-hazard branch flushing.

---

## Table of Contents
1. [Key Features](#key-features)
2. [Processor Architecture](#processor-architecture)
3. [Instruction Set Architecture (ISA)](#instruction-set-architecture-isa)
4. [Pipeline Hazard & Forwarding Handling](#pipeline-hazard--forwarding-handling)
5. [Repository Structure & Module Reference](#repository-structure--module-reference)
6. [Simulation & Verification Guide (ModelSim)](#simulation--verification-guide-modelsim)
7. [Test Program Walkthrough](#test-program-walkthrough)
8. [Future Extensions](#future-extensions)
9. [License](#license)

---

## Key Features
* **16-Bit Datapath & Word-Addressed Memory:** 16-bit program counter, 16-bit instruction encoding, 16-bit ALU, and 256-entry word-addressed instruction (`imem`) and data (`dmem`) memories.
* **Classic 5-Stage Pipeline:** Separated into **Instruction Fetch (`IF`)**, **Instruction Decode (`ID`)**, **Execute (`EX`)**, **Memory Access (`MEM`)**, and **Writeback (`WB`)** using synchronous pipeline registers (`if_id`, `id_ex`, `ex_mem`, `mem_wb`).
* **8-Register Architectural File (`R0`–`R7`):** Dual asynchronous read ports and a single synchronous write port on `posedge clk`, with `R0` permanently hardwired to `16'h0000`.
* **Full Data Forwarding (`forwarding_unit`):** Resolves RAW (Read-After-Write) data hazards by forwarding results directly from `EX/MEM` (`2'b10`) and `MEM/WB` (`2'b01`) to the `EX` stage ALU operands.
* **Load-Use Stall & Branch Flush (`hazard_unit`):** Detects load-use dependencies (`LOAD` followed immediately by a dependent instruction), freezes `PC` and `IF/ID` for one cycle while injecting a NOP bubble into `ID/EX`, and flushes speculative instructions on taken `BEQ` branches.
* **Bottom-Up Testbench Suite:** Every core sub-module has an individual unit testbench alongside the top-level `tb_riscv_16_core.v` integration testbench.

---

## Processor Architecture

```text
+--------+     +-------+     +---------+     +--------+     +--------+     +--------+
| pc_reg | --> | imem  | --> |  if_id  | --> | id_ex  | --> | ex_mem | --> | mem_wb |
+--------+     +-------+     +---------+     +--------+     +--------+     +--------+
    ^                             |              |              |              |
    |                             v              v              v              v
    |                       +-----------+  +----------+   +----------+   +----------+
    +--- branch / stall --- | reg_file  |  |  alu_16  |   |   dmem   |   | WB Mux   |
                            | ctrl_unit |  | fwd_unit |   +----------+   +----------+
                            | haz_unit  |  +----------+                        |
                            +-----------+                                      |
                                  ^                                            |
                                  +------------- writeback (rd, wdata) --------+
