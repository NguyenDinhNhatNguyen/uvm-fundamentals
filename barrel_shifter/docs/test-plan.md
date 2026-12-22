# barrel_shifter test plan

The rules B1 to B5 are in [spec.md](spec.md). One test, `bs_demo_test`, runs a directed part and then random operations.

## Checks

| Check | Where | Rules | Priority | Status | Remark |
|---|---|---|---|---|---|
| Result and zero flag of every operation against a reference function (the 64 bit word `{data, data}` shifted, a different method from the RTL stages) | scoreboard, `RESULT` lines | B3, B4 | P0 | Done | PASS in regression 2026-12-16 |
| `out_valid` equals `in_valid` one clock earlier | scoreboard, SVA `A_LATENCY`, `A_NO_VALID_WITHOUT_INPUT` | B1, B2 | P0 | Done | PASS in regression 2026-12-16 |
| `zero` follows `result` | SVA `A_ZERO_FLAG` | B4 | P0 | Done | PASS in regression 2026-12-16 |
| Outputs are not X when `out_valid` is 1 | SVA `A_OUTPUT_KNOWN` | B3 | P0 | Done | PASS in regression 2026-12-16 |

## Directed scenarios

| Id | Scenario | Rules | Priority | Status | Remark |
|---|---|---|---|---|---|
| U1 | Every mode, every `amt` 0 to 31, on five patterns (0x80000001, 0xFFFFFFFF, 0x00000001, 0x80000000, 0x12345678), back to back | B3, B4, B5 | P0 | Done | PASS in regression 2026-12-16 |
| U2 | Data 0 in every mode (zero flag set) | B4 | P0 | Done | PASS in regression 2026-12-16 |
| U3 | Single operations separated by idle clocks with garbage operands | B1, B2 | P0 | Done | PASS in regression 2026-12-16 |
| U4 | Random operations at two valid densities (50 and 90 percent) | all | P1 | Done | PASS in regression 2026-12-16 |

## Coverage

| Group | Content |
|---|---|
| `cg_bs` | `mode` (4 bins), `amt` (0, 1, 2 to 15, 16, 17 to 30, 31), `zero`, and the crosses mode with amt and mode with zero |

## Bug injection

| BUG | File | Change | Expected to be caught by |
|---|---|---|---|
| 1 | `barrel_shifter_bug_rol.sv` | ROL rotates right | result check in mode 3 |
| 2 | `barrel_shifter_bug_sra.sv` | SRA fills with zeros (logical shift) | result check in mode 2 with a negative `data` |

## Pass criteria

Normal run: `UVM_ERROR` 0, simulator errors (assertion failures) 0, coverage 100 percent. Bug runs: `UVM_ERROR` above 0.

## Open items

| ID | Item | Note | Priority | Status | Remark |
|---|---|---|---|---|---|
| O1 | Reset in the middle of an operation, then normal operation again | step "O1: reset after 1 to 4 accepted operations, then normal operations" of `bs_demo_test` | P1 | Done | PASS in regression 2026-12-22. Mutant check: `out_valid` without reset is caught in this step. |

Priority: P0 must, P1 should, P2 could (reset, data path and protocol rules P0, random mix P1, extra measurements P2).

Totals: 9 Done, 0 In progress, 0 Not started.
