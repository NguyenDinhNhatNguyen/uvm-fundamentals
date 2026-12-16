// Smoke: 4 words in, 4 words out. Quick check that the testbench and the DUT are alive.
class sf_smoke_seq extends sf_base_seq;

  `uvm_object_utils(sf_smoke_seq)

  function new(string name = "sf_smoke_seq");
    super.new(name);
  endfunction

  task body;
    repeat (2) cyc(0, 0);
    repeat (4) cyc(1, 0);
    repeat (4) cyc(0, 1);
    repeat (2) cyc(0, 0);
    cp_log("F2: 4 words written and read back in order");
  endtask

endclass
