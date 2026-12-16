// 4 words in, 4 words out.
class sf_smoke_test extends sf_base_test;

  `uvm_component_utils(sf_smoke_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    seq = sf_smoke_seq::type_id::create("seq");
  endfunction

endclass
