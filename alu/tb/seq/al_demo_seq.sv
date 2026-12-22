// Directed: every operation on corner operands (back to back), shift amounts, gaps with garbage operands.
// Then random operations with random valid density.
class al_demo_seq extends uvm_sequence #(al_tlm);

  `uvm_object_utils(al_demo_seq)

  int unsigned num_rand = 400;

  function new(string name = "al_demo_seq");
    super.new(name);
  endfunction

  task cyc(bit v, bit [2:0] o, bit [7:0] a, bit [7:0] b);
    al_tlm t = al_tlm::type_id::create("t");
    start_item(t);
    t.valid = v; t.op = o; t.a = a; t.b = b;
    finish_item(t);
  endtask

  task idle(int unsigned n);
    repeat (n) cyc(0, $urandom, $urandom, $urandom);   // invalid clocks carry garbage operands
  endtask

  // reset between two clocks of the traffic
  task do_rst();
    al_tlm t = al_tlm::type_id::create("t");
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
    bit [7:0] corner[5] = '{8'h00, 8'h01, 8'h7F, 8'h80, 8'hFF};
    int unsigned dens[2] = '{50, 90};

    idle(4);
    // U2, U4, U5, U6: every operation on corner operands, back to back
    for (int o = 0; o < 8; o++) begin
      foreach (corner[i]) foreach (corner[j]) cyc(1, o, corner[i], corner[j]);
      idle(3);                                          // U7
    end
    cp_log("U2, U4, U5, U6: every operation on corner operands, back to back");
    // U3: shift amounts 0 to 7
    for (int o = 5; o <= 6; o++) begin
      for (int s = 0; s < 8; s++) cyc(1, o, 8'hA5, s);
      for (int s = 0; s < 8; s++) cyc(1, o, 8'h81, s);
      idle(2);
    end
    cp_log("U3: shift amounts 0 to 7");
    // U1: single operations separated by idle clocks
    for (int o = 0; o < 8; o++) begin cyc(1, o, $urandom, $urandom); idle(1 + (o % 3)); end
    cp_log("U1: single operations separated by idle clocks");
    // U8: random operations, two valid densities
    foreach (dens[ph])
      repeat (num_rand / 2) begin
        if ($urandom_range(99) < dens[ph]) cyc(1, $urandom, $urandom, $urandom);
        else                               cyc(0, $urandom, $urandom, $urandom);
      end
    idle(6);
    cp_log("U8: random operations, two valid densities");
    // O1: reset after 1 to 4 accepted operations, back to back. The last one is withdrawn by the reset
    for (int n = 2; n <= 5; n++) begin
      repeat (n) cyc(1, $urandom, $urandom, $urandom);
      do_rst();
      repeat (n) cyc(1, $urandom, $urandom, $urandom);
      idle(4);
    end
    cp_log("O1: reset after 1 to 4 accepted operations, then normal operations");
  endtask

endclass
