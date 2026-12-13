---
title: 'Technical research: RV32I v2.1 traps and misalignment'
type: technical
topic: 'RV32I v2.1 traps and misalignment'
decision: 'Identify Version 2.1 requirements and open policy choices for trap/environment-related base instructions and misaligned loads/stores; leave project behavior undecided.'
source: 'Official RISC-V Version 2.1 specification'
sources:
  - https://www2.eecs.berkeley.edu/Pubs/TechRpts/2016/EECS-2016-118.html
status: complete
preset: standard
validation: normal
claims: {unverified: 1}
created: '2026-12-13'
updated: '2026-12-13'
---

# Technical research: RV32I v2.1 traps and misalignment

**Decision this research serves:** Identify Version 2.1 requirements and open policy choices for trap/environment-related base instructions and misaligned loads/stores; leave project behavior undecided.

## Executive summary

The selected Version 2.1 document treats CSR operations and user-level counters as part of RV32I, even though privileged architecture is excluded. It also defines ECALL/EBREAK at an execution-environment/debug boundary and allows trap-based delegation for SYSTEM operations and misaligned data accesses. The project can keep privileged trap machinery out of the core, but must decide what external interface/environment supplies delegated behavior to retain a full v2.1 claim.

The specification supports both hardware and trap-and-emulate approaches for misaligned data access; such accesses need not be atomic. No project policy is selected here. The cited primary source is authoritative for the chosen historical revision; no independent publisher was consulted in this focused research, so ledger claims remain marked unverified under the normal cross-check rule.

## Trap- and environment-related base instructions

The selected source is the archived *RISC-V Instruction Set Manual, Volume I: User-Level ISA, Version 2.1*, Technical Report UCB/EECS-2016-118, published by UC Berkeley on May 31, 2016 [1]. The title matters: this is the User-Level ISA, not the separate privileged-architecture specification.

Version 2.1 includes six CSR operations (CSRRW/CSRRS/CSRRC and their immediate forms) in the SYSTEM opcode. It says only a handful of read-only counter CSRs are accessible in the standard user-level base ISA, and requires the basic 64-bit cycle, time, and retired-instruction counters in RV32I implementations. The counters may use software-maintained upper halves, but that option relies on a trap handler [1, §§2.8, pp. 20–23]. Thus, excluding the privileged architecture does not by itself remove these CSR instructions or counters from the selected RV32I v2.1 target.

The user-level specification defines ECALL as a request to the supporting execution environment and EBREAK as a transfer to a debugging environment; it does not prescribe an operating-system ABI or a debugger protocol. More generally, whether an exception becomes a trap is execution-environment-dependent. The base ISA may be subset in hardware only if missing functionality is implemented through opcode traps and software emulation by a more privileged layer. It explicitly allows a simple implementation to trap all SYSTEM instructions to one software handler [1, §§1.1, 1.3, 2.8–2.9, pp. 5–7, 20–23].

RV32I uses four-byte instruction alignment. A taken branch or an unconditional jump to a non-four-byte-aligned target raises an instruction-address-misaligned exception; a not-taken conditional branch does not. JALR clears target bit 0, but its resulting target can still be two-byte-aligned and therefore misaligned for RV32I [1, §2.2, p. 11; §2.4, p. 16].

Version 2.1 also declares all-zero instruction encodings illegal and reserves the all-ones encoding as illegal [1, §1.1, p. 6]. The document does not give one blanket runtime rule for every encoding outside the implemented instruction set; the base-ISA subset rule instead calls for opcode traps and software emulation where the missing functionality is part of the target. For forward compatibility, FENCE and FENCE.I reserved fields must be ignored by base implementations, while standard software should zero them [1, §2.5, pp. 19–20].

## Misaligned loads and stores

Version 2.1 says the base ISA supports misaligned data accesses. They may be very slow, and unlike naturally aligned loads/stores, they are not guaranteed atomic. A simple implementation may use a machine trap and software handler to handle them; the specification does not mandate atomicity for these accesses [1, §2.6, pp. 18–19].

Consequently, a core without a privileged architecture can still delegate this behavior, but the project must define an external execution-environment contract capable of completing or emulating the access. **[ASSUMPTION: This is the intended integration boundary for this project.]** Merely stopping on every misaligned access would not provide the specified behavior unless the project explicitly narrows its conformance target.

## Project policy options

| Area | Option | Consequence |
|---|---|---|
| SYSTEM instructions, CSR operations, and counters | Implement CSR state and required counters in the core; expose ECALL/EBREAK as environment/debug events | [ASSUMPTION: This reduces external emulation needs but adds architectural state and interfaces to the core.] |
| SYSTEM instructions, CSR operations, and counters | Delegate SYSTEM operations through a trap/event interface to an external execution environment | [ASSUMPTION: This keeps privileged trap machinery out of the core; the external environment must emulate required user-level behavior, including the counters.] |
| Misaligned data accesses | Complete accesses in hardware | Directly supports the base behavior; split accesses need not be atomic. |
| Misaligned data accesses | Raise a delegated exception for software emulation | Permitted by Version 2.1. [ASSUMPTION: The external handler needs a contract for access completion and instruction restart.] |
| Base functionality omitted from hardware | Trap and delegate to software emulation when that functionality remains part of the target | Required for a full base-ISA claim when hardware omits functionality; this does not define one rule for every reserved encoding [1, §1.1, p. 5]. |
| Reserved encodings and fields | Apply the explicit rule for each encoding/field; decide any remaining project behavior without treating all cases as equivalent | Version 2.1 marks all-zero and all-ones encodings illegal, while FENCE/FENCE.I reserved fields must be ignored for forward compatibility [1, §1.1, p. 6; §2.5, pp. 19–20]. |

These are implementation choices, not a selection of project policy. For a full v2.1 claim, delegated behavior still needs to be implemented by the surrounding execution environment; treating a required operation as a terminal unsupported case instead narrows the target.

## Cross-dimension insights

This focused run covers one standards dimension. Its key boundary finding is that “no privileged architecture” is not equivalent to “no SYSTEM instructions”: v2.1 places CSR operations and required user counters in the base ISA while leaving trap delivery and environment services to an execution environment.

## Recommendations

No implementation policy is selected. Record the chosen CSR/counter boundary, ECALL/EBREAK behavior, and misaligned-access strategy in the compliance matrix before deriving stories. Keep the target labeled full RV32I v2.1 only if hardware or the surrounding environment supplies all required behavior.

## Open questions

1. For the “no privileged architecture” boundary, should the plan include the six base CSR operations and mandatory user counters in core hardware, or define an external environment interface that handles/emulates SYSTEM behavior (with ECALL/EBREAK surfaced as environment/debug events)?
2. Should misaligned loads/stores be completed in hardware or delegated for software emulation? Either way, the intended non-atomic behavior should be explicit.

## Source appendix

| Ref. | Finding supported | Publisher / publication date | Accessed | Source |
|---|---|---|---|---|
| [1] | Version 2.1 normative requirements and execution-environment delegation | UC Berkeley EECS, May 31, 2016 | 2026-12-13 | [Technical Report UCB/EECS-2016-118](https://www2.eecs.berkeley.edu/Pubs/TechRpts/2016/EECS-2016-118.html) ([PDF](https://www2.eecs.berkeley.edu/Pubs/TechRpts/2016/Archive/EECS-2016-118.pdf)) |

## Staleness map

The target is the specifically selected, archived Version 2.1 document; these normative claims do not change with time. Recheck only if the project changes its target revision or claims conformance to a different edition. The technical-pack time windows for current software versions and ecosystem signals do not apply to this fixed-edition standards interpretation.
