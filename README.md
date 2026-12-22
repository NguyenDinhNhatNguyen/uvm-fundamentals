# uvm-fundamentals

UVM testbenches for small building blocks: datapath, memory, FIFO and control logic. Written while learning SystemVerilog and UVM.

Part of [UVM-IP-Verification](https://github.com/NguyenDinhNhatNguyen/UVM-IP-Verification), split by topic. Same testbench style, scripts and license as the rest of the set.

Author: Nguyen Dinh Nhat Nguyen

The mux RTL here is my own, written with the same ports as the sample mux from Special Topics in IC System Design 2 (CE435, Chuyên đề thiết kế hệ vi mạch 2), University of Information Technology (UIT), VNU-HCM. The course RTL is not included.

UVM testbenches for small open-source IP blocks. Every testbench checks data with a reference and an actual path, prints clear `STIMULUS`, `EXPECTED`, `ACTUAL`, `MATCHED` or `MISMATCHED` lines, and has a bug-injection run that proves the testbench can fail.

| IP | Description | Status |
|---|---|---|
| [sync_fifo](sync_fifo) | Synchronous FIFO with almost_full and almost_empty, own RTL, spec and test plan first, six goal-based tests including reset mid-traffic, queue reference model, SVA, coverage cross, three bug-injection runs, Makefile | Done |
| [mux](mux) | Serializing mux, own RTL, queue reference model, also runs against the course mux, two bug-injection runs | Done |
| [arbiter](arbiter) | Round-robin arbiter, own RTL, expected-grant model, starvation check, two bug-injection runs | Done |
| [alu](alu) | 8 bit ALU with a 2 stage pipeline, own RTL, reference function, flag coverage, two bug-injection runs | Done |
| [sync_ram](sync_ram) | Simple dual-port RAM, own RTL, read-first memory model, two bug-injection runs | Done |
| [crc8](crc8) | CRC-8 generator, own RTL, model by polynomial division and the catalogue check value 0xF4, two bug-injection runs | Done |
| [barrel_shifter](barrel_shifter) | 32 bit barrel shifter (shift, arithmetic shift, rotate), own RTL, reference function, two bug-injection runs | Done |
| [lfsr](lfsr) | 16 bit LFSR with tap mask and seed load, own RTL, reference model, period check, two bug-injection runs | Done |
| [divider](divider) | 16 bit unsigned divider (16 clocks, divide by zero flag), own RTL, reference by / and %, two bug-injection runs | Done |
| [multiplier](multiplier) | 16 x 16 signed multiplier (3 pipeline stages), own RTL, reference product, two bug-injection runs | Done |
| [debouncer](debouncer) | Input debouncer (8 clocks, 2 flop sync, edge pulses), own RTL, one clock reference model, two bug-injection runs | Done |
| [clk_div](clk_div) | Clock divider (ratio 2 to 255, 50 percent duty for odd ratios), own RTL, model and period measurement, two bug-injection runs | Done |
| [ecc_secded](ecc_secded) | SECDED extended Hamming encoder and decoder (32 data bits, 39 bit codeword), own RTL, reference model, every single and double bit error, two bug-injection runs | Done |

## Tools

Tested with Questa 10.2c (local, UVM 1.1d): all IPs, with `./run_all.sh` giving ALL OK in the regression of 2026-12-22 (`NSEED=5`): 137 lines, 110 normal runs PASS and 27 bug runs CAUGHT. Questa 2021.2 was used for UART and SPI only. Not tested with other simulators.

## Run

All IPs in one command (normal runs and bug-injection runs, prints a table):

```
./run_all.sh              # about 10 to 15 minutes with Questa
./run_all.sh alu  # only the IPs named
NSEED=5 ./run_all.sh      # 5 random seeds per normal test, seeds printed; a failing seed is rerun with WAVE=1 into logs/
```

Each IP has a script that needs no `make`:

```
cd <ip>/sim
./run_questa.sh <test_name>             # random seed
SEED=1 ./run_questa.sh <test_name>      # fixed seed
BUG=1 ./run_questa.sh <test_name>       # DUT with a deliberate bug, expects UVM_ERROR
WAVE=1 SEED=1 ./run_questa.sh <test_name>  # also logs all signals to vsim.wlf
```

The course-style `Makefile` is also kept: `source env.sh; cd sim; make compile_<ip>; make run test_name=<test_name>`.

Sample logs are in `<ip>/results/`. Each test prints `[CHECKPOINT] n. <step> ... PASS/FAIL` at the end of every phase, so a failing run shows in the log which phase went wrong.

## License

MIT for the testbench code and the RTL written for this repository, see [LICENSE](LICENSE). The third-party DUTs keep their own licenses, see [LICENSE-NOTES.md](LICENSE-NOTES.md).
