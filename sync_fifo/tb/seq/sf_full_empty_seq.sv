// Boundaries: fill, writes at full, drain, reads at empty, almost_full and almost_empty on the way.
class sf_full_empty_seq extends sf_base_seq;

  `uvm_object_utils(sf_full_empty_seq)

  function new(string name = "sf_full_empty_seq");
    super.new(name);
  endfunction

  task body;
    repeat (2) cyc(0, 0);
    fill();
    cp_log("F2, F3, F12, F13: fill to full through AE_LEVEL and AF_LEVEL");
    full_writes();
    cp_log("F4, F9: writes at full are dropped, also a write together with a read");
    drain();
    cp_log("F5, F12, F13: drain to empty through AF_LEVEL and AE_LEVEL");
    empty_reads();
    cp_log("F6, F9: reads at empty are ignored, also a read together with a write");
  endtask

endclass
