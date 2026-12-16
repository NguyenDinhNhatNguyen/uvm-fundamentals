// Reset in the middle of traffic: with words stored, at full with a dropped write, then normal traffic again.
class sf_reset_seq extends sf_base_seq;

  `uvm_object_utils(sf_reset_seq)

  function new(string name = "sf_reset_seq");
    super.new(name);
  endfunction

  task body;
    repeat (2) cyc(0, 0);
    repeat (depth / 2) cyc(1, 0);
    rst3();
    cp_log("F14: reset with depth / 2 words stored, FIFO empty after");
    fill();
    cyc(1, 0);                       // dropped write, the overflow pulse would come in the next clock
    rst3();
    cp_log("F14: reset at full right after a dropped write, no overflow pulse after reset");
    simul();
    repeat (depth + 2) cyc(0, 1);
    cp_log("F14: normal traffic after the resets");
  endtask

endclass
