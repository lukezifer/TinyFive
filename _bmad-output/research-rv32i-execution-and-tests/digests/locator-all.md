## Question 1

- `src/rom.vhd:21 (rom) @ 79cacaa` — instruction memory entity.
- `src/cpu.vhd:38 (behaviour) @ 79cacaa` — top-level datapath and control wiring.
- `src/ctrl.vhd:45 (behaviour) @ 79cacaa` — opcode control decode.
- `src/imm_gen.vhd:36 (behaviour) @ 79cacaa` — immediate generation.
- `src/alu_ctrl.vhd:36 (behaviour) @ 79cacaa` — funct-field ALU decode.
- `src/alu.vhd:41 (behaviour) @ 79cacaa` — arithmetic and logic execution.
- `src/branch_cmp.vhd:41 (behaviour) @ 79cacaa` — branch comparisons.
- `src/pc.vhd:35 (behaviour) @ 79cacaa` — program-counter state.
- `src/reg.vhd:36 (behaviour) @ 79cacaa` — register state.
- `src/ram.vhd:45 (behaviour) @ 79cacaa` — data-memory behavior.
- `src/types.vhd:35 (alu_op_enum) @ 79cacaa` — shared operation types.

Searches: entity/architecture declarations and opcode, funct, ALU, branch, memory and register control signals at commit `79cacaa`.

## Question 2

- `test/` contains 11 VUnit testbenches; `test/tb_cpu.vhd:55 (test_runner_setup) @ 79cacaa` is the integration bench locator.
- `run.py:1 (VUnit) @ 79cacaa` — VUnit runner and source registration.
- `Makefile:24 (test) @ 79cacaa` — test target.
- `pyproject.toml:1 (project) @ 79cacaa` — project and test dependency metadata.

Searches: test runner setup, suite/assertion calls, VUnit runner configuration and source registration at commit `79cacaa`.
