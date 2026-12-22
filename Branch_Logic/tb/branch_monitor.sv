// ============================================================================
// Branch_Logic/branch_monitor.sv
// ============================================================================
class branch_monitor extends uvm_monitor;
  `uvm_component_utils(branch_monitor)
  virtual branch_if vif;
  uvm_analysis_port #(branch_item) ap;

  function new(string name = "branch_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ap = new("ap", this);
    if (!uvm_config_db#(virtual branch_if)::get(this, "", "vif", vif))
      `uvm_fatal("NO_VIF", "Khong tim thay branch_if cho Monitor")
  endfunction

  task run_phase(uvm_phase phase);
    branch_item item;
    @(vif.drv_cb); // Bo qua mau rac x tai t=0
    forever begin
      @(vif.mon_cb);
      item = branch_item::type_id::create("item");
      item.branch                 = vif.mon_cb.branch;
      item.branch_estimation      = vif.mon_cb.branch_estimation;
      item.alu_zero               = vif.mon_cb.alu_zero;
      item.funct3                 = vif.mon_cb.funct3;
      item.pc                     = vif.mon_cb.pc;
      item.imm                    = vif.mon_cb.imm;
      item.branch_taken           = vif.mon_cb.branch_taken;
      item.branch_target_actual   = vif.mon_cb.branch_target_actual;
      item.branch_prediction_miss = vif.mon_cb.branch_prediction_miss;
      ap.write(item);
    end
  endtask
endclass
