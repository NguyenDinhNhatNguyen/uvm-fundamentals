#!/usr/bin/env bash
# Compile and run one test with Questa (no make needed).
#   ./run_questa.sh [test_name] [extra vsim plusargs, e.g. +NUM_RAND=600]
#   BUG=1 ./run_questa.sh      dut/bugs/sync_fifo_bug_overflow.sv (write accepted when full)
#   BUG=2 ./run_questa.sh      dut/bugs/sync_fifo_bug_full.sv (full one entry early)
#   BUG=3 ./run_questa.sh      dut/bugs/sync_fifo_bug_af.sv (almost_full one entry late)
#   SEED=123 ./run_questa.sh   fixed seed (default: random)
set -u
HERE="$(cd "$(dirname "$0")" && { pwd -W 2>/dev/null || pwd; })"; R="$(cd "$HERE/.." && { pwd -W 2>/dev/null || pwd; })"; T="$R/tb"
TEST="${1:-sf_demo_test}"; shift || true
DEFS=""; for a in "$@"; do case "$a" in +define+*) DEFS="$DEFS $a";; esac; done   # e.g. +define+DB_N=4 (parameter of the DUT)
cd "$HERE" && rm -rf work && vlib work > /dev/null
: > compile.log
v() { vlog $DEFS "$@" 2>&1 | tee -a compile.log | grep -E "^\*\* Error" ; true; }
DUT="$R/dut/sync_fifo.sv"; [ "${BUG:-0}" = 1 ] && DUT="$R/dut/bugs/sync_fifo_bug_overflow.sv"; [ "${BUG:-0}" = 2 ] && DUT="$R/dut/bugs/sync_fifo_bug_full.sv"; [ "${BUG:-0}" = 3 ] && DUT="$R/dut/bugs/sync_fifo_bug_af.sv"
v -sv "$DUT"
v "$R/inf/clk_rst_if.sv"
v "$R/inf/fifo_if.sv"
v "+incdir+$T/tlm" "$T/tlm/sf_tlm_pkg.svh"
v "+incdir+$T/cfg" "$T/cfg/sf_cfg_pkg.svh"
v "+incdir+$T/seq" "$T/seq/sf_seq_pkg.svh"
v "+incdir+$T/agt" "$T/agt/sf_agent_pkg.svh"
v "+incdir+$T/chk" "$T/chk/sf_chk_pkg.svh"
v "+incdir+$T/cov" "$T/cov/sf_cov_pkg.svh"
v "+incdir+$T/env" "$T/env/sf_env_pkg.svh"
v "+incdir+$T/tst" "$T/tst/sf_test_pkg.svh"
v -sv "$T/env/top.sv"
grep -q "^\*\* Error" compile.log && { echo "COMPILE FAILED, see compile.log"; exit 1; }
vopt +acc top -o vopt_top > /dev/null 2>&1
DO="cov.do"; [ "${WAVE:-0}" = 1 ] && DO="wave.do"   # WAVE=1 logs all signals to vsim.wlf
rm -f top.ucdb
vsim -c -coverage -assertdebug -sv_seed "${SEED:-random}" vopt_top -do "assertion pass -log off -enable -r /*; do $DO" "+UVM_TESTNAME=$TEST" "$@" 2>&1 | tee run.log
echo "---- summary ($TEST)"
grep -E "CHECKPOINT|summary|cg_fifo=|UVM_(WARNING|ERROR|FATAL) :" run.log | sed 's|.*\] ||'
echo "simulator errors (assertion failures): $(grep -c "^# \*\* Error" run.log)"
vcover report -assert -details top.ucdb 2>/dev/null | awk '/^\//{a=$1} /\([0-9]+\) +[0-9]+ +[0-9]+ *$/{n++; if ($NF==0) {m++; z=z" "a}} END{printf "assertions: %d, never passed: %d%s\n", n, m, (m ? " (" substr(z,2) ")" : "")}'
