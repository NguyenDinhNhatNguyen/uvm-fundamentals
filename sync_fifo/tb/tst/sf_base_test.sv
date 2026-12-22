class sf_base_test extends uvm_test;

  `uvm_component_utils(sf_base_test)

  sf_env       env_h;
  sf_cfg       tb_cfg;
  sf_base_seq  seq;      // created by each test

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    tb_cfg = sf_cfg::type_id::create("tb_cfg");
    void'(uvm_config_db #(int unsigned)::get(this, "", "SF_DEPTH", tb_cfg.depth));
    void'(uvm_config_db #(int unsigned)::get(this, "", "SF_AF", tb_cfg.af_level));
    void'(uvm_config_db #(int unsigned)::get(this, "", "SF_AE", tb_cfg.ae_level));
    uvm_config_db #(sf_cfg)::set(this, "*", "TB_CONFIG", tb_cfg);
    env_h = sf_env::type_id::create("env", this);
  endfunction

  task run_phase(uvm_phase phase);
    int n;
    if ($value$plusargs("NUM_RAND=%d", n)) tb_cfg.num_rand = n;
    seq.depth    = tb_cfg.depth;
    seq.num_rand = tb_cfg.num_rand;
    phase.raise_objection(this, "sf test running");
    seq.start(env_h.agent.sequencer);
    repeat (10) @(posedge env_h.agent.driver.vif.clk);   // let the monitor see the last clocks
    phase.drop_objection(this, "sf test done");
  endtask

endclass
