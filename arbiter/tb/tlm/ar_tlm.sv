// Stimulus for one clock: the value of req
class ar_tlm extends uvm_sequence_item;

  `uvm_object_utils(ar_tlm)

  bit       reset;   // 1: reset the DUT for 2 clocks, the other fields are not used
  bit [3:0] req;

  function new(string name = "ar_tlm");
    super.new(name);
  endfunction

  function string convert2string();
    return reset ? "reset" : $sformatf("req=%04b", req);
  endfunction

endclass

// Values sampled at one rising clock edge (before the edge)
class ar_cycle extends uvm_object;

  `uvm_object_utils(ar_cycle)

  bit       rst;
  bit [3:0] req, grant;

  function new(string name = "ar_cycle");
    super.new(name);
  endfunction

endclass
