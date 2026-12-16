// All phases in one run: the directed part of every other test, then random traffic.
class sf_demo_seq extends sf_base_seq;

  `uvm_object_utils(sf_demo_seq)

  function new(string name = "sf_demo_seq");
    super.new(name);
  endfunction

  task body;
    repeat (2) cyc(0, 0);
    fill();
    cp_log("F2, F3: fill to full, the first two words are the data corners 00 and FF");
    full_writes();
    cp_log("F4, F9: writes at full are dropped, also a write together with a read");
    drain();
    cp_log("F5: drain to empty");
    empty_reads();
    cp_log("F6, F9: reads at empty are ignored, also a read together with a write");
    simul();
    cp_log("F7, F11: simultaneous write and read at mid level, more than 2 x depth words in total");
    rand_phases();
    cp_log("F10: random phases");
  endtask

endclass
