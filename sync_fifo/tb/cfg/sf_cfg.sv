class sf_cfg extends uvm_object;

  `uvm_object_utils(sf_cfg)

  int unsigned depth    = 16;   // must match DEPTH of the DUT instance in top.sv
  int unsigned num_rand = 300;  // random clocks after the directed part
  int unsigned af_level = 14;   // AF_LEVEL of the DUT instance
  int unsigned ae_level = 2;    // AE_LEVEL of the DUT instance

  function new(string name = "sf_cfg");
    super.new(name);
  endfunction

endclass
