// Reset in the middle of traffic and at full.
class sf_reset_test extends sf_base_test;

  `uvm_component_utils(sf_reset_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    seq = sf_reset_seq::type_id::create("seq");
  endfunction

endclass
