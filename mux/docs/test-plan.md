# mux test plan

Rule IDs refer to [spec.md](spec.md).

| ID | Rule | Check | Stimulus | Checker | Coverage | Priority | Status | Remark |
|---|---|---|---|---|---|---|---|---|
| X1 | M1 | State after reset | reset at start | `mx_sb`, SVA `A_VALID_KNOWN` | none | P0 | Done | PASS in regression 2026-12-16 |
| X2 | M2, M4, M5 | Every accepted word comes out in order, byte by byte | single words on each channel, then random words | `mx_sb` queue model | `cp_chan`, `cp_data` | P0 | Done | PASS in regression 2026-12-16 |
| X3 | M5 | Corner data | 00000000, FFFFFFFF, 12345678, 80000001, one-hot bytes on each channel | `mx_sb` | `cp_chan x cp_data` | P0 | Done | PASS in regression 2026-12-16 |
| X4 | M5 | Bytes appear on the selected line only | all words | SVA `A_ONE_LINE`, `mx_sb` | none | P0 | Done | PASS in regression 2026-12-16 |
| X5 | M3 | `q_full` matches the number of outstanding words | burst of back-to-back requests until the queue is full | `mx_sb` flag check every clock | `cp_level` full | P0 | Done | PASS in regression 2026-12-16 |
| X6 | M6 | `valid` runs are multiples of 4 | all | `mx_sb`, SVA `A_VALID_RUN` | none | P0 | Done | PASS in regression 2026-12-16 |
| X7 | M7 | A waiting word starts within 4 clocks | all | `mx_sb` | none | P0 | Done | PASS in regression 2026-12-16 |
| X8 | M2, M3 | The driver waits while `q_full` is 1 and no request is lost or doubled | bursts with `idle_clks = 0` | `mx_sb`, SVA `A_NO_REQ_WHEN_FULL` | `cp_gap` zero | P0 | Done | PASS in regression 2026-12-16 |
| X9 | M2 to M7 | Random traffic with random gaps | random words | all | `cp_gap`, `cp_level` | P1 | Done | PASS in regression 2026-12-16 |
| O1 | M1 | Reset in the middle of an operation, then normal operation again | O1: reset with 1 to 6 words outstanding, then one word on every channel | `mx_sb` | none | P1 | Done | PASS in regression 2026-12-22. Mutant check: `cnt` without reset is caught in this step. |

Bug injection:

| File | Bug | Expected failure |
|---|---|---|
| `dut/bugs/mux_bug_order.sv` | bytes are sent least significant byte first | X2, X3 |
| `dut/bugs/mux_bug_full.sv` | `q_full` is set at 5 outstanding words instead of 6 | X5 |

Priority: P0 must, P1 should, P2 could (reset, data path and protocol rules P0, random mix P1, extra measurements P2).

Totals: 10 Done, 0 In progress, 0 Not started.
