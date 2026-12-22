// Stimulus for one clock: start, in_valid and the byte (an idle clock carries a garbage byte)
class cr_tlm extends uvm_sequence_item;

  `uvm_object_utils(cr_tlm)

  bit       reset;   // 1: reset the DUT for 4 clocks, the other fields are not used
  bit       start, valid;
  bit [7:0] data;

  function new(string name = "cr_tlm");
    super.new(name);
  endfunction

  function string convert2string();
    return reset ? "reset" : $sformatf("start=%0b valid=%0b data=0x%02h", start, valid, data);
  endfunction

endclass

// Values sampled at one rising clock edge (before the edge)
class cr_cycle extends uvm_object;

  `uvm_object_utils(cr_cycle)

  bit       rst, start, valid;
  bit [7:0] data, crc;
  bit       crc_valid;

  function new(string name = "cr_cycle");
    super.new(name);
  endfunction

endclass
