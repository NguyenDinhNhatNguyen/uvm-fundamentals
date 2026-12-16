// Directed fill/drain/boundary traffic followed by random clocks. Plusarg +NUM_RAND=<n> (default 300).
class sf_demo_test extends sf_base_test;

  `uvm_component_utils(sf_demo_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    seq = sf_demo_seq::type_id::create("seq");
  endfunction

endclass
