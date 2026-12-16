## Question 1 — load-bearing claims

- The PC addresses ROM with `pc_out(9 downto 2)`; `rom_instr` supplies register addresses and the control opcode. `src/cpu.vhd:81-117 (behaviour) @ 79cacaa`.
- The asynchronous test mux assigns `cpu_instr`, while the control and register ports use `rom_instr`; the immediate source also selects only `pc_out` or `rom_instr`. `src/cpu.vhd:91-117 (behaviour) @ 79cacaa`; `src/cpu.vhd:168-179 (test_cpu) @ 79cacaa`; `src/cpu.vhd:228-239 (imm_gen_src) @ 79cacaa`.
- The opcode decoder has arms for R, OP-IMM, JALR, branch, store, JAL, LUI and AUIPC; unmatched opcodes take the default path with register writes disabled. No load-opcode arm appears in the decoder. `src/ctrl.vhd:51-180 (decode) @ 79cacaa`.
- The immediate generator handles B, OP-IMM, S, LUI, JAL and JALR opcodes, and outputs zero for other opcodes. `src/imm_gen.vhd:42-89 (immediate) @ 79cacaa`.
- ALU control maps R/I funct fields and uses ADD for S/U, while unmatched formats select ZERO. The ALU implements the enumerated arithmetic, logic, shift and compare operations. `src/alu_ctrl.vhd:43-137 (control) @ 79cacaa`; `src/alu.vhd:54-128 (calculate) @ 79cacaa`.
- Branch comparison implements BEQ/BNE/BLT/BGE/BLTU/BGEU. `src/branch_cmp.vhd:51-120 (compare) @ 79cacaa`.
- PC state resets to zero, loads a target, or increments by four. `src/pc.vhd:45-58 (counter) @ 79cacaa`.
- Register state is a 32-entry array with synchronous reset/write and asynchronous dual reads. `src/reg.vhd:38-71 (write_data, read_data) @ 79cacaa`.
- RAM stores bytes in rising-edge writes, serves asynchronous reads with sign/zero extension, and implements little-endian byte order. `src/ram.vhd:47-83 (data_store) @ 79cacaa`; `src/ram.vhd:85-134 (data_read) @ 79cacaa`.

## What was searched for and not found

The opcode decoder was searched for the load opcode alongside its other opcode arms; no corresponding case arm was found at `79cacaa`.
