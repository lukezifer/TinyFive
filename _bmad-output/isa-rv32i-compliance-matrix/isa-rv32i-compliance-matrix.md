---
title: RV32I Base Compliance Matrix
status: draft
mode: freeform
target: RV32I base only; no optional extensions or privileged architecture
specification_revision: RISC-V ISA Manual, Volume I: User-Level ISA, Version 2.1 (UCB/EECS-2016-118)
sources:
  - _bmad-output/research-rv32i-execution-and-tests/research-rv32i-execution-and-tests.md
  - _bmad-output/research-rv32i-v2-1-traps-and-misalignment/research-rv32i-v2-1-traps-and-misalignment.md
---

# RV32I Base Compliance Matrix

## Target and specification
<!-- open -->

- Target: RV32I base only; optional extensions and privileged architecture are excluded.
- Authoritative specification revision: *RISC-V Instruction Set Manual, Volume I: User-Level ISA, Version 2.1* (UCB/EECS-2016-118).
- Initial repository evidence: [RV32I execution and tests](../research-rv32i-execution-and-tests/research-rv32i-execution-and-tests.md).

## Instruction coverage
<!-- open -->

| Instruction or requirement | Normative behavior | RTL location and status | Verification evidence |
|---|---|---|---|

## Shared architectural rules
<!-- open -->

- Implement the six base CSR operations and required user-level 64-bit cycle, time, and retired-instruction counters in the core.
- Surface ECALL, EBREAK, and architectural exceptions through external event outputs; do not add privileged trap machinery.
- Complete misaligned loads/stores in hardware. Atomicity is not required by Version 2.1.
- See [trap and misalignment research](../research-rv32i-v2-1-traps-and-misalignment/research-rv32i-v2-1-traps-and-misalignment.md) for the source-backed constraints and alternatives.

## Verification and acceptance
<!-- open -->

- Support all instructions in RV32I Base Integer Instruction Set v2.1; other unprivileged extensions are excluded.
- Have a testbench testing all of these instructions.
- Provide documentation coverage.
- Run a small test program containing these instructions in a simulator.
- Simulator: GHDL. Test harness: VUnit.
- Unit tests should cover representative cases and important edge/variant cases.
- The simulator program should assert expected final state and report pass/fail.
- Documentation should provide a per-instruction reference with encoding, semantics, and links to RTL/tests.

## Planning handoff
<!-- open -->

- Desired outputs: a plan, epics, and stories. The user intends to implement the work themselves.

## Gaps and open questions
<!-- open -->

- Define behavior for reserved/unsupported encodings, applying Version 2.1's explicit illegal-encoding and reserved-field rules without assuming one blanket behavior for every encoding.
