# crc8 test plan

Rule IDs refer to [spec.md](spec.md).

| ID | Rule | Check | Stimulus | Checker | Coverage | Priority | Status | Remark |
|---|---|---|---|---|---|---|---|---|
| K1 | C1 | State after reset | reset at start | `cr_sb` | none | P0 | Done | PASS in regression 2026-12-16 |
| K2 | C7 | Standard vector, independent of the model | "123456789" with `start` on the first byte | `cr_sb` standard vector check (`crc` must be 0xF4) | none | P0 | Done | PASS in regression 2026-12-16 |
| K3 | C3, C4 | CRC of random messages | messages of 1 to 16 random bytes | `cr_sb` bitwise reference model | `cp_data`, `cp_len` | P0 | Done | PASS in regression 2026-12-16 |
| K4 | C4 | Data corners | bytes 00, FF, 55, AA, 01, 80 | `cr_sb` | `cp_data` | P0 | Done | PASS in regression 2026-12-16 |
| K5 | C3 | `start` together with the first byte | every message | `cr_sb`, SVA `A_START_CLEAR` is for K6 | `cp_start` with byte | P0 | Done | PASS in regression 2026-12-16 |
| K6 | C2 | `start` alone clears `crc` | start pulses between messages | `cr_sb`, SVA `A_START_CLEAR` | `cp_start` alone | P0 | Done | PASS in regression 2026-12-16 |
| K7 | C5 | `crc` holds while idle | gaps inside a message and between messages | `cr_sb`, SVA `A_HOLD` | `cp_gap` | P0 | Done | PASS in regression 2026-12-16 |
| K8 | C6 | `crc_valid` timing | all | SVA `A_VALID_DELAY` | none | P0 | Done | PASS in regression 2026-12-16 |
| K9 | C3 | Messages that continue after a gap | gaps of 0 to 4 clocks between bytes | `cr_sb` | `cp_gap` | P0 | Done | PASS in regression 2026-12-16 |
| O1 | C1 | Reset in the middle of an operation, then normal operation again | O1: reset in the middle of a message, then the standard vector | `cr_sb` | none | P1 | Done | PASS in regression 2026-12-22. Mutant check: `crc` without reset is caught in this step. |

Bug injection:

| File | Bug | Expected failure |
|---|---|---|
| `dut/bugs/crc8_bug_poly.sv` | polynomial 0x31 instead of 0x07 | K2, K3 |
| `dut/bugs/crc8_bug_start.sv` | `start` together with a byte does not clear the CRC | K3, K5 |

Priority: P0 must, P1 should, P2 could (reset, data path and protocol rules P0, random mix P1, extra measurements P2).

Totals: 10 Done, 0 In progress, 0 Not started.
