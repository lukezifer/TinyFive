---
topic: RV32I v2.1 traps and misalignment
type: technical
decision: Identify v2.1 requirements and open policy choices for trap/environment-related base instructions and misaligned loads/stores; leave project behavior undecided.
preset: standard
created: 2026-12-13T16:28
---

- (decision) Approved focused technical explore: determine RV32I Base Integer Instruction Set v2.1 behavior and required environment/privileged support for trap-related base encodings; identify options without selecting project policy.
- (decision) Approved focused technical explore: determine v2.1 misaligned load/store requirements and delegated behavior; present implementation choices for the plan.
- (decision) Effort: configured standard preset; focused/straightforward, no fan-out or workflow orchestration, up to 8 sources per round and depth 2, normal validation, red-team off. Primary source: official RISC-V v2.1 specification.
- (source) Round 1: retrieved and text-extracted the archived official Version 2.1 report; used §§1.1, 1.3, 2.2, 2.4–2.9 for base subset/trap, jump alignment, CSR/counter, ECALL/EBREAK, FENCE, and misaligned-access requirements. Bibliographic metadata cross-checked against the UC Berkeley EECS report page. Accessed 2026-12-13.
- (claim) ref=[1] status=unverified class=normative pub=2016-05 — Version 2.1 defines six CSR operations and mandates user-level 64-bit cycle, time, and retired-instruction counters for RV32I.
- (claim) ref=[1] status=unverified class=normative pub=2016-05 — Version 2.1 defines ECALL/EBREAK at the execution-environment/debug boundary and allows SYSTEM trap delegation to a software handler.
- (claim) ref=[1] status=unverified class=normative pub=2016-05 — Version 2.1 supports misaligned loads/stores; they need not be atomic and may be handled by a machine trap and software handler.
- (claim) ref=[1] status=unverified class=normative pub=2016-05 — Version 2.1 raises instruction-address-misaligned exceptions on taken branches or jumps with non-four-byte-aligned targets; not-taken conditional branches do not raise this exception.
- (event) Completed focused Version 2.1 research and mechanical citation check. The fresh-context semantic-check agents could not launch (tool returned unsupported-model errors); direct source reading supports the cited claims, but no independent publisher check was obtained, so the claims remain unverified in the ledger.
