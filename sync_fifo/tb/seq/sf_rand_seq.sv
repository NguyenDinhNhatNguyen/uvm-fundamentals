// Random traffic only, three phases: write-heavy, read-heavy, balanced.
class sf_rand_seq extends sf_base_seq;

  `uvm_object_utils(sf_rand_seq)

  function new(string name = "sf_rand_seq");
    super.new(name);
  endfunction

  task body;
    repeat (2) cyc(0, 0);
    rand_phases();
    cp_log("F10: random phases");
  endtask

endclass
