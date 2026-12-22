// Directed: all pairs of edge values (back to back), signs, single operations with gaps carrying garbage operands.
// Then random operations with random valid density.
class mu_demo_seq extends uvm_sequence #(mu_tlm);

  `uvm_object_utils(mu_demo_seq)

  int unsigned num_rand = 400;

  function new(string name = "mu_demo_seq");
    super.new(name);
  endfunction

  task cyc(bit v, bit signed [15:0] a, bit signed [15:0] b);
    mu_tlm t = mu_tlm::type_id::create("t");
    start_item(t);
    t.valid = v; t.a = a; t.b = b;
    finish_item(t);
  endtask

  task idle(int unsigned n);
    repeat (n) cyc(0, $urandom, $urandom);   // invalid clocks carry garbage operands
  endtask

  // reset between two clocks of the traffic
  task do_rst();
    mu_tlm t = mu_tlm::type_id::create("t");
    start_item(t);
    t.reset = 1;
    finish_item(t);
  endtask

  int unsigned cp_n, cp_err;

  // [CHECKPOINT] line for the phase that just ended: PASS when no UVM_ERROR was reported during it.
  // The scoreboard can report an error a few clocks after the stimulus, so it may land in the next phase.
  function void cp_log(string what);
    uvm_report_server rs = uvm_report_server::get_server();
    int unsigned      e  = rs.get_severity_count(UVM_ERROR);
    cp_n++;
    `uvm_info("CHECKPOINT", $sformatf("%0d. %s ... %s", cp_n, what, e == cp_err ? "PASS" : "FAIL"), UVM_NONE)
    cp_err = e;
  endfunction

  task body;
    bit signed [15:0] e[6] = '{16'sd0, 16'sd1, -16'sd1, -16'sd32768, 16'sd32767, 16'sd1234};
    int unsigned dens[2] = '{50, 90};

    idle(4);
    // U1: all pairs of edge values, back to back
    foreach (e[i]) foreach (e[j]) cyc(1, e[i], e[j]);
    idle(4);
    cp_log("U1: all pairs of edge values, back to back");
    // U2: signs: positive and negative operands in all four combinations
    cyc(1, 7, 9); cyc(1, -7, 9); cyc(1, 7, -9); cyc(1, -7, -9);
    cyc(1, -300, -300); cyc(1, 200, -200); cyc(1, -32768, -32768); cyc(1, 32767, -32768);
    idle(3);
    cp_log("U2: signs: positive and negative operands in all four combinations");
    // U3: single operations separated by idle clocks
    for (int k = 0; k < 6; k++) begin cyc(1, $urandom, $urandom); idle(1 + (k % 4)); end
    cp_log("U3: single operations separated by idle clocks");
    // U4: random operations, two valid densities
    foreach (dens[ph])
      repeat (num_rand / 2) begin
        if ($urandom_range(99) < dens[ph]) cyc(1, $urandom, $urandom);
        else                               cyc(0, $urandom, $urandom);
      end
    idle(6);
    cp_log("U4: random operations, two valid densities");
    // O1: reset after 1 to 4 accepted operations, back to back. The last one is withdrawn by the reset
    for (int n = 2; n <= 5; n++) begin
      repeat (n) cyc(1, $urandom, $urandom);
      do_rst();
      repeat (n) cyc(1, $urandom, $urandom);
      idle(4);
    end
    cp_log("O1: reset after 1 to 4 accepted operations, then normal operations");
  endtask

endclass
