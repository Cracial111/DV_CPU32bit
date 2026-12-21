// ============================================================================
// ALU/alu_driver.sv
// ============================================================================
class alu_driver extends uvm_driver #(alu_item);
  `uvm_component_utils(alu_driver)
  virtual alu_if vif;

  function new(string name = "alu_driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db#(virtual alu_if)::get(this, "", "vif", vif))
      `uvm_fatal("NO_VIF", "Khong tim thay alu_if cho Driver")
  endfunction

  task run_phase(uvm_phase phase);
    vif.drv_cb.src_A  <= 32'd0;
    vif.drv_cb.src_B  <= 32'd0;
    vif.drv_cb.alu_op <= `ALU_OP_NOP;

    forever begin
      seq_item_port.get_next_item(req);
      @(vif.drv_cb);
      vif.drv_cb.src_A  <= req.src_A;
      vif.drv_cb.src_B  <= req.src_B;
      vif.drv_cb.alu_op <= req.alu_op;
      seq_item_port.item_done();
    end
  endtask
endclass
