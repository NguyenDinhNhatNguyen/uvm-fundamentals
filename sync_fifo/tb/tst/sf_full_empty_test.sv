// Full, empty, almost_full and almost_empty boundaries.
class sf_full_empty_test extends sf_base_test;

  `uvm_component_utils(sf_full_empty_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    seq = sf_full_empty_seq::type_id::create("seq");
  endfunction

endclass
