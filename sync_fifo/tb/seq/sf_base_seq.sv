// Base sequence: one-clock stimulus tasks, the phases the tests are built from, and the checkpoint log.
class sf_base_seq extends uvm_sequence #(sf_tlm);

  `uvm_object_utils(sf_base_seq)

  int unsigned depth    = 16;
  int unsigned num_rand = 300;

  function new(string name = "sf_base_seq");
    super.new(name);
  endfunction

  // one clock of stimulus with a given write data
  task cycd(bit w, bit r, bit [7:0] d);
    sf_tlm req = sf_tlm::type_id::create("req");
    start_item(req);
    req.wr_en   = w;
    req.rd_en   = r;
    req.wr_data = d;
    finish_item(req);
  endtask

  // one clock of stimulus with random write data
  task cyc(bit w, bit r);
    cycd(w, r, $urandom);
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

  // 3 clocks of reset, then the driver goes on with the next item
  task rst3();
    sf_tlm req = sf_tlm::type_id::create("req");
    start_item(req);
    req.do_rst = 1;
    finish_item(req);
  endtask

  // fill to full, the first two words are the data corners 00 and FF
  task fill();
    for (int i = 0; i < depth; i++)
      cycd(1, 0, i == 0 ? 8'h00 : (i == 1 ? 8'hFF : $urandom));
  endtask

  // at full: writes are dropped, also a write together with a read
  task full_writes();
    repeat (3) cyc(1, 0);
    cyc(1, 1);                       // write dropped, read accepted, count = depth - 1
    cyc(1, 0);                       // full again
  endtask

  task drain();
    repeat (depth) cyc(0, 1);
  endtask

  // at empty: reads are ignored, also a read together with a write
  task empty_reads();
    repeat (3) cyc(0, 1);
    cyc(1, 1);                       // read ignored, write accepted, count = 1
  endtask

  // simultaneous write and read at mid level, more than 2 x depth words in total (pointer wrap)
  task simul();
    repeat (depth / 2) cyc(1, 0);
    repeat (3 * depth) cyc(1, 1);
  endtask

  // three random phases (write-heavy, read-heavy, balanced), then drain and idle
  task rand_phases();
    int unsigned wp[3] = '{70, 30, 50};   // write probability in percent
    int unsigned rp[3] = '{30, 70, 50};   // read probability in percent
    foreach (wp[ph])
      repeat (num_rand / 3) cyc($urandom_range(99) < wp[ph], $urandom_range(99) < rp[ph]);
    repeat (depth + 2) cyc(0, 1);
    repeat (2) cyc(0, 0);
  endtask

endclass
