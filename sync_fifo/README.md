# sync_fifo: synchronous FIFO testbench

UVM testbench for a synchronous FIFO written for this repository (`dut/sync_fifo.sv`). The specification in [docs/spec.md](docs/spec.md) and the test plan in [docs/test-plan.md](docs/test-plan.md) were written before the testbench.

## DUT summary

`DATA_W = 8`, `DEPTH = 16`, `AF_LEVEL = 14`, `AE_LEVEL = 2`, first-word fall-through read, synchronous active-high reset. `almost_full` and `almost_empty` follow `count` without delay. A write when `full` is dropped, a read when `empty` is ignored, and `overflow` and `underflow` pulse for one clock after a dropped access. All rules are in the specification.

## Architecture

```
sf_demo_seq -> sf_driver (reset, then wr_en / wr_data / rd_en per clock) -> sync_fifo
sf_monitor samples every clock -> sf_sb (queue model: flags, count, pulses, read data)
                               -> sf_cov (operation x level cross, pulses, data corners)
fifo_if: SVA A_COUNT_RANGE, A_NOT_FULL_AND_EMPTY, A_FULL_EQ, A_EMPTY_EQ, A_FULL_DROP, A_EMPTY_HOLD,
         A_WRITE_INC, A_READ_DEC, A_BOTH_SAME, A_OVERFLOW_PULSE, A_UNDERFLOW_PULSE, A_AF_EQ, A_AE_EQ
```

The scoreboard keeps a queue as the reference model. At every clock it checks `count`, `full`, `empty`, `overflow` and `underflow` against the model, then applies that clock's write and read and compares the read data.

## Tests

Each test runs one sequence. All sequences extend `sf_base_seq`, which holds the one-clock tasks and the phases (fill, drain, writes at full, reads at empty, simultaneous traffic, random phases).

| Test | Goal | Test plan rows |
|---|---|---|
| `sf_smoke_test` | 4 words in, 4 out | F2 |
| `sf_full_empty_test` | full, empty, `almost_full`, `almost_empty` boundaries | F3 to F6, F9, F12, F13 |
| `sf_simul_rw_test` | simultaneous write and read, pointer wrap | F7, F11 |
| `sf_reset_test` | reset with data stored and at full after a dropped write | F14 |
| `sf_rand_test` | random traffic only | F10 |
| `sf_demo_test` | all directed phases, then random | F1 to F11 |

For a reset the sequence sends an item with `do_rst = 1`. The driver holds `rst` for 3 clocks, the monitor sends those clocks with `rst` set, and the scoreboard empties its queue.

`sf_demo_test`: directed fill (first two words are 00 and FF), writes at full, drain, reads at empty, simultaneous write and read at mid level (more than `2 x DEPTH` words, so the pointers wrap), then three random phases (write-heavy, read-heavy, balanced). Plusarg `+NUM_RAND=<n>` sets the random clocks (default 300).

## Run

```
cd sim
./run_questa.sh sf_demo_test
BUG=1 ./run_questa.sh sf_demo_test      # write accepted when full
BUG=2 ./run_questa.sh sf_demo_test      # full one entry early
BUG=3 ./run_questa.sh sf_demo_test      # almost_full one entry late
```

With make (on Windows use `mingw32-make` from Git Bash):

```
make lint                  # verible-verilog-lint on dut/sync_fifo.sv
make run TEST=sf_reset_test SEED=1
make regress NSEED=5       # every test on 5 random seeds
make bug_hunt              # the three bug runs, with the first FAIL checkpoint
make cov                   # covergroup report of the last run
```

A run passes when `UVM_ERROR` is 0 and the line `simulator errors (assertion failures)` is 0. Assertion failures are reported by the simulator and are not counted in `UVM_ERROR`.

## Results (Questa 10.2c)

| Run | Result | Log |
|---|---|---|
| `sf_demo_test`, 25 random seeds | all passed: no read mismatch, no flag error, no assertion failure, `cg_fifo` 100% | `results/sf_demo_test.log` (one seed) |
| `BUG=1` | read mismatches, flag errors, assertions `A_COUNT_RANGE`, `A_FULL_DROP`, `A_READ_DEC` fail | `results/sf_demo_test_bug1.log` |
| `BUG=2` | read mismatches, flag errors, assertion `A_FULL_EQ` fails | `results/sf_demo_test_bug2.log` |
| 6 tests x 5 random seeds (`make regress NSEED=5`, 2026-12-16) | 30 of 30 passed | console table |
| `make bug_hunt` (SEED=1) | BUG=1 first FAIL at checkpoint 2 (F4), BUG=2 at checkpoint 2, BUG=3 at checkpoint 1 (F2, F3): all caught | console table |

A checkpoint counts the UVM_ERRORs reported up to the moment the sequence ends its phase. The monitor reports a clock one edge after the driver set it, so an error in the last clock of a phase shows up in the next checkpoint. BUG=2 makes `full` wrong at the end of the fill, which is why it shows at checkpoint 2.

## Limits

Two configurations are tested: `DEPTH` 16 with `AF_LEVEL` 14 and `AE_LEVEL` 2, and `DEPTH` 8 with `AF_LEVEL` 5 and `AE_LEVEL` 3 (`+define+SF_DEPTH=8 +define+SF_AF=5 +define+SF_AE=3`). `DATA_W` is 8. The bins of `sf_cov` are written for `DEPTH` 16, so the second configuration reaches less coverage. Assertion pass counts from the regression of 2026-12-22: 13 assertions, every one passed at least once.

## Credit

The split into goal-based tests, the `almost_full` and `almost_empty` flags and the make targets follow ideas from [skttienvo211-netizen/verify-fifo-uvm](https://github.com/skttienvo211-netizen/verify-fifo-uvm). No code was copied from it.
