// ============================================================================
// Branch_Logic/branch_driver.sv
// ============================================================================
class branch_driver extends uvm_driver #(branch_item);
  `uvm_component_utils(branch_driver)
  virtual branch_if vif;

  function new(string name = "branch_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual branch_if)::get(this, "", "vif", vif))
      `uvm_fatal("NO_VIF", "Khong tim thay branch_if cho Driver")
  endfunction

  task run_phase(uvm_phase phase);
    vif.drv_cb.branch            <= 1'b0;
    vif.drv_cb.branch_estimation <= 1'b0;
    vif.drv_cb.alu_zero          <= 1'b0;
    vif.drv_cb.funct3            <= 3'b000;
    vif.drv_cb.pc                <= 32'd0;
    vif.drv_cb.imm               <= 32'd0;

    forever begin
      seq_item_port.get_next_item(req);
      @(vif.drv_cb);
      vif.drv_cb.branch            <= req.branch;
      vif.drv_cb.branch_estimation <= req.branch_estimation;
      vif.drv_cb.alu_zero          <= req.alu_zero;
      vif.drv_cb.funct3            <= req.funct3;
      vif.drv_cb.pc                <= req.pc;
      vif.drv_cb.imm               <= req.imm;
      seq_item_port.item_done();
    end
  endtask
endclass
