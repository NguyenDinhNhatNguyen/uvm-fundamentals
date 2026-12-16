// Samples the interface at every rising edge (values before the edge) and sends one sf_cycle per clock.
class sf_monitor extends uvm_monitor;

  `uvm_component_utils(sf_monitor)

  virtual fifo_if vif;
  uvm_analysis_port #(sf_cycle) cyc_ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    cyc_ap = new("cyc_ap", this);
    if (!uvm_config_db #(virtual fifo_if)::get(this, "", "FIFO_VIF", vif))
      `uvm_fatal(get_name(), "Could not retrieve virtual fifo_if FIFO_VIF")
  endfunction

  task run_phase(uvm_phase phase);
    sf_cycle c;
    forever begin
      @(posedge vif.clk);
      // reset clocks are sent with c.rst set so the model can restart; the time before the first reset is skipped
      if (vif.rst === 1'b1) begin
        c = sf_cycle::type_id::create("c");
        c.rst = 1;
        cyc_ap.write(c);
      end
      else if (vif.rst === 1'b0 && !$isunknown(vif.count)) begin
        c = sf_cycle::type_id::create("c");
        c.wr_en     = vif.wr_en;
        c.rd_en     = vif.rd_en;
        c.wr_data   = vif.wr_data;
        c.rd_data   = vif.rd_data;
        c.rd_data_known = !$isunknown(vif.rd_data);
        c.full      = vif.full;
        c.empty     = vif.empty;
        c.almost_full  = vif.almost_full;
        c.almost_empty = vif.almost_empty;
        c.count     = vif.count;
        c.overflow  = vif.overflow;
        c.underflow = vif.underflow;
        cyc_ap.write(c);
      end
    end
  endtask

endclass
