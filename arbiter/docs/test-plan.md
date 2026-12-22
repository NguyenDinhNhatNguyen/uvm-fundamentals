# arbiter test plan

Rule IDs refer to [spec.md](spec.md).

| ID | Rule | Check | Stimulus | Checker | Coverage | Priority | Status | Remark |
|---|---|---|---|---|---|---|---|---|
| R1 | A1 | State after reset and first grant | `req = 1111` right after reset | `ar_sb` | `cp_grant` | P0 | Done | PASS in regression 2026-12-16 |
| R2 | A2 | One grant per clock when requested, none otherwise | single requesters, idle gaps | `ar_sb` | `cp_nreq` | P0 | Done | PASS in regression 2026-12-16 |
| R3 | A3, A4 | Rotation order | all four requesting for 20 clocks, then pairs and triples | `ar_sb` queue of expected grants | `cx_nreq_grant` | P0 | Done | PASS in regression 2026-12-16 |
| R4 | A5 | Never more than one grant | all tests | SVA `A_GRANT_ONEHOT0` | none | P0 | Done | PASS in regression 2026-12-16 |
| R5 | A6 | No grant without a request | requests that drop after one clock | SVA `A_GRANT_NEEDS_REQ`, `ar_sb` | none | P0 | Done | PASS in regression 2026-12-16 |
| R6 | A7 | No starvation | requester 0 or 3 holds `req` while the others change | `ar_sb` wait counter | none | P0 | Done | PASS in regression 2026-12-16 |
| R7 | A2 to A4 | Random request patterns | random `req` each clock with random density | all | `cp_nreq`, `cp_grant` | P0 | Done | PASS in regression 2026-12-16 |
| O1 | A1 | Reset in the middle of an operation, then normal operation again | O1: reset after a grant to each requester, then all four request | `ar_sb` | none | P1 | Done | PASS in regression 2026-12-22. Mutant check: `last` without reset is caught in this step. |

Bug injection:

| File | Bug | Expected failure |
|---|---|---|
| `dut/bugs/arbiter_bug_fixed.sv` | fixed priority (lowest index first) | R3, R6 |
| `dut/bugs/arbiter_bug_nogate.sv` | grant requester 0 when nobody requests | R2, R5 |

Priority: P0 must, P1 should, P2 could (reset, data path and protocol rules P0, random mix P1, extra measurements P2).

Totals: 8 Done, 0 In progress, 0 Not started.
