# Licenses and sources

This repository holds UVM testbenches. Each IP folder has a `dut/` folder with the design under test (DUT) and a `tb/` folder with the testbench.

## Design under test

| IP | DUT source | License | Notes |
|---|---|---|---|
| `sync_fifo` | `sync_fifo.sv` written for this repository | Same license as the testbench code (MIT, see the `LICENSE` file) | Specification in `sync_fifo/docs/spec.md`. `dut/bugs/` holds two copies with one deliberate bug each |
| `mux` | `mux.sv` written for this repository from `mux/docs/spec.md` | Same license as the testbench code (MIT, see the `LICENSE` file) | Same module name and ports as the course mux. The course RTL is not copied into this repository. `dut/bugs/` holds two copies with one deliberate bug each |
| `arbiter` | `arbiter.sv` written for this repository | MIT, see the `LICENSE` file | Specification in `arbiter/docs/spec.md`. `dut/bugs/` holds two copies with one deliberate bug each |
| `alu` | `alu.sv` written for this repository | MIT, see the `LICENSE` file | Specification in `alu/docs/spec.md`. `dut/bugs/` holds two copies with one deliberate bug each |
| `sync_ram` | `sync_ram.sv` written for this repository | MIT, see the `LICENSE` file | Specification in `sync_ram/docs/spec.md`. `dut/bugs/` holds two copies with one deliberate bug each |
| `crc8` | `crc8.sv` written for this repository | MIT, see the `LICENSE` file | Specification in `crc8/docs/spec.md`. `dut/bugs/` holds two copies with one deliberate bug each |
| `barrel_shifter` | `barrel_shifter.sv` written for this repository | MIT, see the `LICENSE` file | Specification in `barrel_shifter/docs/spec.md`. `dut/bugs/` holds two copies with one deliberate bug each |
| `lfsr` | `lfsr.sv` written for this repository | MIT, see the `LICENSE` file | Specification in `lfsr/docs/spec.md`. `dut/bugs/` holds two copies with one deliberate bug each |
| `divider` | `divider.sv` written for this repository | MIT, see the `LICENSE` file | Specification in `divider/docs/spec.md`. `dut/bugs/` holds two copies with one deliberate bug each |
| `multiplier` | `multiplier.sv` written for this repository | MIT, see the `LICENSE` file | Specification in `multiplier/docs/spec.md`. `dut/bugs/` holds two copies with one deliberate bug each |
| `debouncer` | `debouncer.sv` written for this repository | MIT, see the `LICENSE` file | Specification in `debouncer/docs/spec.md`. `dut/bugs/` holds two copies with one deliberate bug each |
| `clk_div` | `clk_div.sv` written for this repository | MIT, see the `LICENSE` file | Specification in `clk_div/docs/spec.md`. `dut/bugs/` holds two copies with one deliberate bug each |
| `ecc_secded` | `ecc_secded.sv` written for this repository | MIT, see the `LICENSE` file | Specification in `ecc_secded/docs/spec.md`. `dut/bugs/` holds two copies with one deliberate bug each |

Files written for this repository (RTL of the later IPs) are marked in their own README.

## Testbench

The testbench code was written by the repository owner, with the folder layout (`tlm`, `cfg`, `agt`, `chk`, `env`, `tst`), the `Makefile` and `env.sh` style taken from a university course skeleton (CE435). The contact details of the course instructor were removed from the headers.

The testbench code, the RTL written for this repository and the documentation are under the MIT license in the `LICENSE` file at the root. The MIT license of the root does not replace the licenses of the third-party DUTs above: `uart_rx/dut` and `uart_tx/dut` stay MIT (Chandra prakash), `spi_master/dut` stays LGPL v2.1 or later and `i2c_master/dut` keeps the OpenCores notice of Richard Herveille. The `Makefile`, `env.sh` and `*_pkg.svh` files follow a course skeleton, so the repository owner should confirm with the course that publishing them under MIT is allowed.

## Before publishing

- Check that the course allows publishing lab work.
- Keep the DUT license files and header notices.
