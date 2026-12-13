## Question 2 — load-bearing claims

- `run.py` creates a VUnit runner configured for VHDL-93, adds `src/*.vhd` and `test/*.vhd`, and sets GHDL compile/elaboration flags. `run.py:3-21 (VUnit.from_argv) @ 79cacaa`.
- `make test` invokes `uv run python run.py`. `Makefile:38-39 (test) @ 79cacaa`.
- Unit benches cover ALU operations, ALU decoding, six branch conditions, opcode control classes, immediate formats, PC reset/load/increment, RAM access widths and endianness, register reset/read/write, and ROM reads. `test/tb_alu.vhd:52-231 (test_runner) @ 79cacaa`; `test/tb_alu_ctrl.vhd:41-165 (test_runner) @ 79cacaa`; `test/tb_branch_cmp.vhd:54-136 (test_runner) @ 79cacaa`; `test/tb_ctrl.vhd:76-180 (test_runner) @ 79cacaa`; `test/tb_imm_gen.vhd:43-129 (test_runner) @ 79cacaa`; `test/tb_pc.vhd:63-173 (test_runner) @ 79cacaa`; `test/tb_ram.vhd:81-233 (test_runner) @ 79cacaa`; `test/tb_reg.vhd:75-155 (test_runner) @ 79cacaa`; `test/tb_rom.vhd:61-79 (test_runner) @ 79cacaa`.
- The CPU bench has one named `nop` case, drives an instruction and reset, and contains no assertion/check call. `test/tb_cpu.vhd:52-72 (test_runner) @ 79cacaa`.
- The types bench assigns enum values and waits; it has no VUnit runner or checks. `test/tb_types.vhd:14-26 (test) @ 79cacaa`.
