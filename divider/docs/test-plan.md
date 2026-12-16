# divider test plan

The rules D1 to D6 are in [spec.md](spec.md). One test, `dv_demo_test`, runs a directed part and then random operations.

## Checks

| Check | Where | Rules | Priority | Status | Remark |
|---|---|---|---|---|---|
| `busy` and `done` equal the model at every clock (the model counts 16 busy clocks after an accepted start) | scoreboard, `CLOCK` lines | D1 to D5 | P0 | Done | PASS in regression 2026-12-16 |
| While `done` is 1: `quotient`, `remainder` and `div0` equal the SystemVerilog `/` and `%` of the operands sampled with `start` | scoreboard, `RESULT` lines | D2, D3, D6 | P0 | Done | PASS in regression 2026-12-16 |
| `busy` and `done` are never X after the first reset | SVA `A_KNOWN` | D1 | P0 | Done | PASS in regression 2026-12-16 |
| `busy` and `done` are never 1 together | SVA `A_NOT_BOTH` | D5 | P0 | Done | PASS in regression 2026-12-16 |
| `done` lasts one clock, except a division by zero started in a done clock | SVA `A_DONE_ONE` | D5 | P0 | Done | PASS in regression 2026-12-16 |
| 16 busy clocks, then `done` with `busy` 0 | SVA `A_LATENCY` | D2 | P0 | Done | PASS in regression 2026-12-16 |
| Division by zero: `done`, `div0` and `quotient` 0xFFFF in the next clock | SVA `A_DIV0` | D3 | P0 | Done | PASS in regression 2026-12-16 |

The two latency assertions skip a start in the clock right after a reset sample, because `rst` changes at the clock edge. The scoreboard still checks that start.

## Directed scenarios

| Id | Scenario | Rules | Priority | Status | Remark |
|---|---|---|---|---|---|
| U1 | Simple divisions (100/7, 0/5, 7/7, 1000/10, 6/3, 12/4), each waits for done | D2 | P0 | Done | PASS in regression 2026-12-16 |
| U2 | All 100 pairs of the edge values 0, 1, 2, 3, 255, 256, 32767, 32768, 65534, 65535, started back to back in the done clock | D2, D3, D4 | P0 | Done | PASS in regression 2026-12-16 |
| U3 | Division by zero, then a normal division (`div0` must clear) | D3 | P0 | Done | PASS in regression 2026-12-16 |
| U4 | `start` held for 6 and 16 clocks while busy, with changing operands | D4, D6 | P0 | Done | PASS in regression 2026-12-16 |
| U5 | Reset in the middle of a division, then a division with the same operands | D1 | P0 | Done | PASS in regression 2026-12-16 |
| U6 | Random operands (zero, 1, 0xFFFF, equal, small divisor, any), random gap from 0 to 30 clocks, random reset | all | P1 | Done | PASS in regression 2026-12-16 |

## Coverage

| Group | Content |
|---|---|
| `cg_div` | operand relation (a<b, a=b, a>b, b=0), edge operand (a=0, b=1, a=0xFFFF, b=0xFFFF, other) |
| `cg_busy_start` | a start while busy |
| `cg_rst_busy` | a reset while busy |
| `cg_b2b` | a start in the done clock |

## Bug injection

| BUG | File | Change | Expected to be caught by |
|---|---|---|---|
| 1 | `divider_bug_equal.sv` | `t > dvs` instead of `t >= dvs`, an equal partial remainder is not subtracted | `RESULT` check, U1 (7/7, 6/3) |
| 2 | `divider_bug_div0.sv` | `div0` is not cleared by a normal division | `RESULT` check after U3 |

## Pass criteria

Normal run: `UVM_ERROR` 0, simulator errors (assertion failures) 0, coverage 100 percent. Bug runs: `UVM_ERROR` above 0.

Priority: P0 must, P1 should, P2 could (reset, data path and protocol rules P0, random mix P1, extra measurements P2).

Totals: 13 Done, 0 In progress, 0 Not started.
