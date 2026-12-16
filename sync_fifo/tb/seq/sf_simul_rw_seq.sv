// Simultaneous write and read at mid level until the pointers wrap, then drain.
class sf_simul_rw_seq extends sf_base_seq;

  `uvm_object_utils(sf_simul_rw_seq)

  function new(string name = "sf_simul_rw_seq");
    super.new(name);
  endfunction

  task body;
    repeat (2) cyc(0, 0);
    simul();
    cp_log("F7, F11: simultaneous write and read, more than 2 x depth words in total");
    repeat (depth + 2) cyc(0, 1);
    cp_log("F5: drain to empty");
  endtask

endclass
