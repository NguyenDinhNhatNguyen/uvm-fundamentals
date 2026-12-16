// Simultaneous write and read with pointer wrap.
class sf_simul_rw_test extends sf_base_test;

  `uvm_component_utils(sf_simul_rw_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    seq = sf_simul_rw_seq::type_id::create("seq");
  endfunction

endclass
