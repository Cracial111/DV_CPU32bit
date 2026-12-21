// ============================================================================
// ALU/alu_monitor.sv
// ============================================================================
class alu_monitor extends uvm_monitor;
  `uvm_component_utils(alu_monitor)
  virtual alu_if vif;
  uvm_analysis_port #(alu_item) ap;

  function new(string name = "alu_monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    ap = new("ap", this);
    if (!uvm_config_db#(virtual alu_if)::get(this, "", "vif", vif))
      `uvm_fatal("NO_VIF", "Khong tim thay alu_if cho Monitor")
  endfunction

  task run_phase(uvm_phase phase);
    alu_item item;
    @(vif.drv_cb);
    forever begin
      @(vif.mon_cb);
      item = alu_item::type_id::create("item");
      item.src_A      = vif.mon_cb.src_A;
      item.src_B      = vif.mon_cb.src_B;
      item.alu_op     = vif.mon_cb.alu_op;
      item.alu_result = vif.mon_cb.alu_result;
      item.alu_zero   = vif.mon_cb.alu_zero;
      ap.write(item);
    end
  endtask
endclass
