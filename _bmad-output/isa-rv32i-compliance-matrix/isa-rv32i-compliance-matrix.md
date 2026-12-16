---
title: RV32I Base Compliance Matrix
status: final
mode: step-by-step
target: RV32I v2.1 core-only subset; optional extensions and privileged trap machinery are excluded
specification_revision: RISC-V ISA Manual, Volume I: User-Level ISA, Version 2.1 (UCB/EECS-2016-118)
updated: '2026-12-16'
sources:
  - _bmad-output/research-rv32i-execution-and-tests/research-rv32i-execution-and-tests.md
  - _bmad-output/research-rv32i-v2-1-traps-and-misalignment/research-rv32i-v2-1-traps-and-misalignment.md
---

# RV32I Base Compliance Matrix

## Target and specification

- Target: an explicitly documented core-only RV32I v2.1 subset; optional extensions and privileged trap machinery are excluded.
- Claim boundary: conformance is limited to instructions and behavior implemented in the core. SYSTEM/counter and unsupported behavior outside the core may use external event outputs. Misaligned loads/stores are required to complete in hardware.
- Authoritative specification revision: *RISC-V Instruction Set Manual, Volume I: User-Level ISA, Version 2.1* (UCB/EECS-2016-118).
- Initial repository evidence: [RV32I execution and tests](../research-rv32i-execution-and-tests/research-rv32i-execution-and-tests.md).

## Instruction coverage

| Instruction or requirement | Normative behavior | RTL location and status | Verification evidence |
|---|---|---|---|
| `LUI`, `AUIPC` | Load 20-bit U-immediate and build PC-relative upper-immediate address | `src/imm_gen.vhd`, `src/ctrl.vhd`, `src/cpu.vhd`; partial RTL support exists | `test/tb_imm_gen.vhd`, `test/tb_ctrl.vhd`; end-to-end assertions missing |
| `JAL`, `JALR` | PC-relative or register-relative link transfer | `src/imm_gen.vhd`, `src/pc.vhd`, `src/cpu.vhd`; partial RTL support exists | Unit coverage exists for immediate/PC/control pieces; no end-to-end assertion |
| `BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU` | Conditional transfer when the comparison predicate holds | `src/branch_cmp.vhd`, `src/cpu.vhd`; implemented | `test/tb_branch_cmp.vhd`; six conditions covered |
| `LB`, `LH`, `LW`, `LBU`, `LHU` | Load sign-/zero-extended values from memory | `src/ram.vhd` supports byte/halfword/word reads; `src/ctrl.vhd` has no load-opcode case | `test/tb_ram.vhd`; no CPU load decode or end-to-end verification |
| `SB`, `SH`, `SW` | Store low bytes or halfword/word at a byte address | `src/ram.vhd` and store data paths exist; CPU decode/load-store integration is incomplete | `test/tb_ram.vhd`; no CPU store decode or end-to-end verification |
| `ADDI`, `SLTI`, `SLTIU`, `XORI`, `ORI`, `ANDI`, `SLLI`, `SRLI`, `SRAI` | Immediate arithmetic, comparison, logic, and shifts | `src/imm_gen.vhd`, `src/alu_ctrl.vhd`, `src/alu.vhd`; partial RTL support exists | Unit ALU/control/ALU-control and immediate tests exist |
| `ADD`, `SUB`, `SLL`, `SLT`, `SLTU`, `XOR`, `SRL`, `SRA`, `OR`, `AND` | Register arithmetic, comparison, logic, and shifts | `src/alu.vhd`, `src/alu_ctrl.vhd`; implemented | `test/tb_alu.vhd`, `test/tb_alu_ctrl.vhd` |
| `FENCE`, `FENCE.I` | Memory/ instruction ordering with reserved fields zero/ignored according to v2.1 | No explicit CPU decode or behavior | No dedicated coverage |
| `ECALL`, `EBREAK` | Request supporting execution environment or debugging environment behavior | Not implemented; the core-only subset may expose external event outputs for delegation | No coverage |
| `CSRRW`, `CSRRS`, `CSRRC`, `CSRRWI`, `CSRRSI`, `CSRRCI` | User-level CSR operations | Not implemented; the external-environment contract and any required six operations/counters must be explicitly scoped | No coverage |
| Reserved and unsupported encodings | Apply explicit v2.1 rules per encoding/field; illegal encodings and reserved fields are not one blanket case | No project policy or decoder trap contract yet | No coverage |

## Shared architectural rules

- Complete misaligned loads/stores in hardware. Atomicity is not required by Version 2.1.
- Surface `ECALL`, `EBREAK`, unsupported SYSTEM encodings, and architectural exceptions that are outside the core as external event outputs; do not add privileged trap machinery.
- Keep CSR state and the required user-level 64-bit cycle, time, and retired-instruction counters outside the core-only subset unless a later implementation scope explicitly includes them.
- Define an external-environment contract if CSR operations or counters are supplied outside the core, including event type, input/output data, and response/restart behavior.
- Apply reserved and unsupported encoding rules individually: all-zero and all-ones encodings are illegal, and FENCE/FENCE.I reserved fields are ignored by the base implementation.
- JAL/JALR/branch instruction-address misalignment behavior must either be detected by the core and exposed as an event or explicitly marked outside the core-only subset.
- See [trap and misalignment research](../research-rv32i-v2-1-traps-and-misalignment/research-rv32i-v2-1-traps-and-misalignment.md) for the source-backed constraints.

## Verification and acceptance

- Support only the instructions and behavior declared inside the core-only subset; optional extensions and privileged architecture are excluded.
- Test every included instruction with representative and important edge/variant cases.
- Add contract-level tests for external `ECALL`, `EBREAK`, CSR/system-event, and counter-interface responses without claiming a core implementation of privileged machinery.
- Test misaligned load/store completion for byte, halfword, word, and both instruction encodings where applicable.
- Test illegal all-zero/all-ones encodings and reserved FENCE/FENCE.I fields according to the explicit policy.
- Test unsupported/reserved encodings that remain in the core scope with a defined decoder/error result.
- Run a small simulator program containing the included instructions and assert expected final architectural state.
- Simulator: GHDL. Test harness: VUnit.
- Unit tests must assert final state or outputs; named cases without assertions are not acceptance evidence.
- Documentation must provide per-instruction or per-contract coverage with encoding, semantics, RTL location, and test links.

## Planning handoff

- Desired outputs: an implementation plan, epics, and stories for repository-owner implementation.
- Split work by architectural rule, instruction family, RTL integration, external-environment contract, and verification.
- Do not generate privileged trap machinery or claim full RV32I v2.1 conformance beyond the selected core-only subset.

## Gaps and open questions

- **Resolved:** the claim is a core-only RV32I v2.1 subset; misaligned loads/stores are completed in hardware; CSR/counter behavior is outside core implementation but covered through a contract; ECALL/EBREAK and delegated SYSTEM behavior use external event outputs.
- Define exact external event signal names, widths, payload, and response/restart semantics for ECALL, EBREAK, CSR/SYSTEM delegation, and instruction misalignment.
- Complete load/store decode and CPU integration, or document them as excluded from the subset.
- Define the project-specific result for unsupported encodings beyond explicit v2.1 illegal and reserved-field rules.
- Replace the no-check CPU VUnit case with assertions for final PC, registers, memory, and external events.
- Decide whether FENCE/FENCE.I receive dedicated behavior or are explicitly outside the subset.
