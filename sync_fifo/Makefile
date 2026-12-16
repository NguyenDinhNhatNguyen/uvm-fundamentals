# Short names for the usual runs. Each target calls sim/run_questa.sh, so make is optional.
#   make lint                 verible-verilog-lint on the RTL
#   make run TEST=sf_reset_test SEED=1
#   make regress NSEED=5      every test on NSEED random seeds, PASS/FAIL table
#   make bug_hunt             the three bug runs, each must be caught
#   make cov                  covergroup report of the last run
# On Windows use mingw32-make from Git Bash. The msys2 make (/usr/bin/make) did not pass LM_LICENSE_FILE to vsim here.
TEST  ?= sf_demo_test
SEED  ?= random
NSEED ?= 3
TESTS  = sf_smoke_test sf_full_empty_test sf_simul_rw_test sf_reset_test sf_rand_test sf_demo_test

.PHONY: lint run regress bug_hunt cov clean

lint:
	verible-verilog-lint dut/sync_fifo.sv

run:
	cd sim && SEED=$(SEED) ./run_questa.sh $(TEST)

regress:
	@cd sim && for t in $(TESTS); do for i in $$(seq 1 $(NSEED)); do \
	  s=$$((RANDOM * 32768 + RANDOM)); \
	  SEED=$$s ./run_questa.sh $$t > /dev/null 2>&1; \
	  if grep -q "UVM_ERROR :    0" run.log && ! grep -q "^# \*\* Error" run.log; then r=PASS; else r=FAIL; fi; \
	  printf "%-20s seed %-11s %s\n" $$t $$s $$r; done; done

bug_hunt:
	@cd sim && for b in 1 2 3; do \
	  BUG=$$b SEED=1 ./run_questa.sh sf_demo_test > /dev/null 2>&1; \
	  if grep -q "UVM_ERROR :    0" run.log && ! grep -q "^# \*\* Error" run.log; then r="NOT CAUGHT"; else r=CAUGHT; fi; \
	  printf "BUG=%s %-10s %s\n" $$b "$$r" "$$(grep -m1 -E '\[CHECKPOINT\] .* FAIL' run.log | sed 's/.*\[CHECKPOINT\] //')"; done

cov:
	cd sim && vcover report -cvg -details top.ucdb | grep -E "TYPE|Coverpoint|Cross|ZERO"

clean:
	cd sim && rm -rf work *.ucdb transcript compile.log run.log design.bin vsim.wlf
