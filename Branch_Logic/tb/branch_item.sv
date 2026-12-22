// ============================================================================
// Branch_Logic/branch_item.sv
// ============================================================================
class branch_item extends uvm_sequence_item;
  rand logic        branch;
  rand logic        branch_estimation;
  rand logic        alu_zero;
  rand logic [2:0]  funct3;
  rand logic [31:0] pc;
  rand logic [31:0] imm;

       logic        branch_taken;
       logic [31:0] branch_target_actual;
       logic        branch_prediction_miss;

  `uvm_object_utils_begin(branch_item)
    `uvm_field_int(branch,                 UVM_ALL_ON | UVM_BIN)
    `uvm_field_int(branch_estimation,      UVM_ALL_ON | UVM_BIN)
    `uvm_field_int(alu_zero,               UVM_ALL_ON | UVM_BIN)
    `uvm_field_int(funct3,                 UVM_ALL_ON | UVM_BIN)
    `uvm_field_int(pc,                     UVM_ALL_ON | UVM_HEX)
    `uvm_field_int(imm,                    UVM_ALL_ON | UVM_HEX)
    `uvm_field_int(branch_taken,           UVM_ALL_ON | UVM_BIN)
    `uvm_field_int(branch_target_actual,   UVM_ALL_ON | UVM_HEX)
    `uvm_field_int(branch_prediction_miss, UVM_ALL_ON | UVM_BIN)
  `uvm_object_utils_end

  constraint c_pc_imm_corner {
    pc  dist {32'h0000_0000 := 5, 32'hFFFF_FFFC := 5, [32'h0000_0004:32'hFFFF_FFF8] :/ 90};
    imm dist {32'h0000_0000 := 5, 32'hFFFF_FFFC := 5, [32'h0000_0004:32'hFFFF_FFF8] :/ 90};
  }

  function new(string name = "branch_item");
    super.new(name);
  endfunction
endclass
