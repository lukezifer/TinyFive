---
title: 'Codebase research: RV32I execution and tests'
type: codebase
ask: 'make this riscv implementation isa complete with bmad. Please help me set it up and guide me through the process!'
repository: '/mnt/Data/workspace/risc_v_tiny'
commit: '79cacaa69aca21e2ab32334d54915f822e381756'
branch: 'master'
status: complete
validation: 'normal'
claims:
  verified: 7
created: '2026-12-13'
updated: '2026-12-13'
---

# Codebase research: RV32I execution and tests

## Questions

1. How does an instruction move through fetch, decode, immediate/control generation, execution, and architectural state updates? (how)
2. How do the VUnit testbenches cover individual units and end-to-end CPU behavior, and how are they run? (how)

The codebase firewall was not in force; I performed the repository trace directly.

## 1. How does an instruction move through fetch, decode, immediate/control generation, execution, and architectural state updates?

The PC supplies ROM with `pc_out(9 downto 2)`. The fetched `rom_instr` supplies the register addresses and opcode sent to the register file and main control unit; the ALU control and RAM also receive instruction fields from it. (`src/cpu.vhd:81-117 (behaviour) @ 79cacaa`; `src/cpu.vhd:119-146 (alu_control) @ 79cacaa`)

The CPU defines a mux that assigns `cpu_instr` from `test_instr` when test mode is on, but the register and control ports above use `rom_instr`. The immediate generator input is selected from `pc_out` or `rom_instr`, not `cpu_instr`. (`src/cpu.vhd:91-117 (behaviour) @ 79cacaa`; `src/cpu.vhd:168-179 (test_cpu) @ 79cacaa`; `src/cpu.vhd:228-239 (imm_gen_src) @ 79cacaa`)

The opcode decoder handles R, OP-IMM, JALR, branch, store, JAL, LUI and AUIPC cases. Other opcodes take a default path that disables register writes; the decoder contains no load-opcode case. (`src/ctrl.vhd:51-180 (decode) @ 79cacaa`)

The immediate generator assembles B, OP-IMM, S, LUI and JAL immediates, has a special JALR path using `regs1_in`, and outputs zero for other opcodes. AUIPC sets `pc_imm`, causing the CPU to pass `pc_out` as the generator input; the generator interprets bits 6:0 as an opcode and defaults to zero when none of its cases match. (`src/imm_gen.vhd:42-89 (immediate) @ 79cacaa`; `src/ctrl.vhd:154-166 (auipc) @ 79cacaa`; `src/cpu.vhd:228-239 (imm_gen_src) @ 79cacaa`)

ALU control decodes `funct3` and instruction bit 30 for R/I operations, uses ADD for S/U operations, and selects ZERO for other ALU operation types. The ALU implements ADD, AND, OR, SLL, signed/unsigned less-than, arithmetic/logical right shift, SUB and XOR, then derives a zero flag from its result. The branch comparator separately implements BEQ, BNE, BLT, BGE, BLTU and BGEU. (`src/alu_ctrl.vhd:43-137 (control) @ 79cacaa`; `src/alu.vhd:54-128 (calculate) @ 79cacaa`; `src/branch_cmp.vhd:51-120 (compare) @ 79cacaa`)

Register writes select PC+4 for jumps, the immediate for `imm_in`, RAM data for `mem_to_reg`, or ALU data otherwise. The PC loads the computed target when a branch is taken or a jump is selected; otherwise it increments by four. (`src/cpu.vhd:196-226 (reg_write_src, pc_src) @ 79cacaa`; `src/pc.vhd:45-58 (counter) @ 79cacaa`)

The register file is a 32-entry array with synchronous reset/write and asynchronous dual reads. Data RAM is byte-addressed and stores on a rising edge; asynchronous reads sign- or zero-extend byte/halfword values or return a word, with bytes laid out little-endian. (`src/reg.vhd:38-71 (write_data, read_data) @ 79cacaa`; `src/ram.vhd:47-83 (data_store) @ 79cacaa`; `src/ram.vhd:85-134 (data_read) @ 79cacaa`)

## 2. How do the VUnit testbenches cover individual units and end-to-end CPU behavior, and how are they run?

`run.py` creates a VUnit runner for VHDL-93, adds all source and test VHDL files, and configures GHDL flags. The `make test` target runs `uv run python run.py`. (`run.py:3-21 (VUnit.from_argv) @ 79cacaa`; `Makefile:38-39 (test) @ 79cacaa`)

Unit testbenches exercise ALU operations, ALU field decoding, all six branch conditions, main-control opcode classes, immediate formats, PC reset/load/increment, RAM byte/halfword/word accesses and little-endian layout, register reset/read/write, and ROM reads. (`test/tb_alu.vhd:52-231 (test_runner) @ 79cacaa`; `test/tb_alu_ctrl.vhd:41-165 (test_runner) @ 79cacaa`; `test/tb_branch_cmp.vhd:54-136 (test_runner) @ 79cacaa`; `test/tb_ctrl.vhd:76-180 (test_runner) @ 79cacaa`; `test/tb_imm_gen.vhd:43-129 (test_runner) @ 79cacaa`; `test/tb_pc.vhd:63-173 (test_runner) @ 79cacaa`; `test/tb_ram.vhd:81-233 (test_runner) @ 79cacaa`; `test/tb_reg.vhd:75-155 (test_runner) @ 79cacaa`; `test/tb_rom.vhd:61-79 (test_runner) @ 79cacaa`)

The CPU bench has only a named `nop` case: it drives an instruction and reset, but performs no assertion or check. The types bench only assigns enum values and waits; it has no VUnit runner or checks. (`test/tb_cpu.vhd:52-72 (test_runner) @ 79cacaa`; `test/tb_types.vhd:14-26 (test) @ 79cacaa`)

## Where the answers meet

Both questions reach the `cpu` entity: the execution path uses ROM-sourced instructions, while the CPU testbench contains only a no-check `nop` case. (`src/cpu.vhd:91-117 (behaviour) @ 79cacaa`; `test/tb_cpu.vhd:52-72 (test_runner) @ 79cacaa`)

## Prior documents

No prior research documents or ADRs were found.
