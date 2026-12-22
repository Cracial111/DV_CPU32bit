// ============================================================================
// Branch_Logic/branch_agent.sv
// ============================================================================
class branch_agent extends uvm_agent;
  `uvm_component_utils(branch_agent)
  uvm_sequencer #(branch_item) sqr;
  branch_driver                drv;
  branch_monitor               mon;
  branch_cov                   cov;

  function new(string name = "branch_agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    mon = branch_monitor::type_id::create("mon", this);
    cov = branch_cov::type_id::create("cov", this);
    if (get_is_active() == UVM_ACTIVE) begin
      sqr = uvm_sequencer#(branch_item)::type_id::create("sqr", this);
      drv = branch_driver::type_id::create("drv", this);
    end
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    mon.ap.connect(cov.analysis_export);
    if (get_is_active() == UVM_ACTIVE)
      drv.seq_item_port.connect(sqr.seq_item_export);
  endfunction
endclass
