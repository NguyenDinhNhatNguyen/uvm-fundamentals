# sync_fifo test plan

Rule IDs refer to [spec.md](spec.md).

| ID | Rule | Check | Stimulus | Checker | Coverage | Priority | Status | Remark |
|---|---|---|---|---|---|---|---|---|
| F1 | R1 | State after reset | reset at start | `sf_sb` flag check, SVA | none | P0 | Done | PASS in regression 2026-12-16 |
| F2 | R2, R4 | Written data is read back in order | fill, drain, random traffic | `sf_sb` queue model | `cp_wdata` | P1 | Done | PASS in regression 2026-12-16 |
| F3 | R2 | FIFO becomes full after `DEPTH` writes | fill | `sf_sb` flag check, SVA `A_FULL_EQ` | `cp_level` full | P0 | Done | PASS in regression 2026-12-16 |
| F4 | R5 | Write when full is dropped | extra writes at full, write with read at full | `sf_sb`, SVA `A_FULL_DROP` | `cx_op_level` (write at full) | P0 | Done | PASS in regression 2026-12-16 |
| F5 | R3 | FIFO becomes empty after `DEPTH` reads | drain | `sf_sb` flag check, SVA `A_EMPTY_EQ` | `cp_level` empty | P0 | Done | PASS in regression 2026-12-16 |
| F6 | R6 | Read when empty is ignored | extra reads at empty, write with read at empty | `sf_sb`, SVA `A_EMPTY_HOLD` | `cx_op_level` (read at empty) | P0 | Done | PASS in regression 2026-12-16 |
| F7 | R7 | Simultaneous write and read keep `count` | half full, many cycles with both | `sf_sb`, SVA `A_BOTH_SAME` | `cp_op` both, `cp_level` mid | P0 | Done | PASS in regression 2026-12-16 |
| F8 | R8 | `count <= DEPTH`, never full and empty | all | SVA `A_COUNT_RANGE`, `A_NOT_FULL_AND_EMPTY` | none | P0 | Done | PASS in regression 2026-12-16 |
| F9 | R9 | `overflow` and `underflow` pulses | extra writes at full, extra reads at empty | `sf_sb` pulse check | `cp_overflow`, `cp_underflow` | P0 | Done | PASS in regression 2026-12-16 |
| F10 | R2 to R7 | Random traffic with write-heavy, read-heavy and balanced phases | random phases | all | `cx_op_level` | P1 | Done | PASS in regression 2026-12-16 |
| F11 | R4 | Pointer wrap-around | more than `2 x DEPTH` words through the FIFO | `sf_sb` | none | P0 | Done | PASS in regression 2026-12-16 |
| F12 | R10 | `almost_full` at `AF_LEVEL - 1` and `AF_LEVEL`, rising on fill and falling on drain | `sf_full_empty_test` | `sf_sb` flag check, SVA `A_AF_EQ` | `cp_thresh` af_out, af_in, `C_AF_RISE` | P0 | Done | added 2026-12-16 |
| F13 | R11 | `almost_empty` at `AE_LEVEL` and `AE_LEVEL + 1` | `sf_full_empty_test` | `sf_sb` flag check, SVA `A_AE_EQ` | `cp_thresh` ae_in, ae_out, `C_AE_FALL` | P0 | Done | added 2026-12-16 |
| F14 | R1 | Reset in the middle of traffic: with words stored, and at full right after a dropped write (no `overflow` pulse after reset). Normal traffic after | `sf_reset_test` | `sf_sb` (model emptied on reset), all SVA | none | P1 | Done | added 2026-12-16 |
| F15 | R1 to R11 | Second configuration: `DEPTH` 8, `AF_LEVEL` 5, `AE_LEVEL` 3 | `sf_demo_test`, `sf_full_empty_test`, `sf_rand_test` with `+define+SF_DEPTH=8 +define+SF_AF=5 +define+SF_AE=3` | `sf_sb`, all SVA | `sf_cov` bins are written for `DEPTH` 16 | P2 | Done | PASS in regression 2026-12-22 |

Bug injection:

| File | Bug | Expected failure |
|---|---|---|
| `dut/bugs/sync_fifo_bug_overflow.sv` | write is accepted when full, so old data is overwritten | F2, F4, F9 |
| `dut/bugs/sync_fifo_bug_full.sv` | `full` is set one entry early | F3, F8 |
| `dut/bugs/sync_fifo_bug_af.sv` | `almost_full` is set one entry late (`>` instead of `>=`) | F12 |

Priority: P0 must, P1 should, P2 could (reset, data path and protocol rules P0, random mix P1, extra measurements P2).

Totals: 15 Done, 0 In progress, 0 Not started.

Tests: `sf_smoke_test` (F2), `sf_full_empty_test` (F3 to F6, F9, F12, F13), `sf_simul_rw_test` (F7, F11), `sf_reset_test` (F14), `sf_rand_test` (F10), `sf_demo_test` (F1 to F11 in one run).
