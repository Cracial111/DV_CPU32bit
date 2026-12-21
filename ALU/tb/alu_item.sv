// ============================================================================
// ALU/alu_item.sv
// ============================================================================
class alu_item extends uvm_sequence_item;
  rand logic [31:0] src_A;
  rand logic [31:0] src_B;
  rand logic [3:0]  alu_op;
       logic [31:0] alu_result;
       logic        alu_zero;

  `uvm_object_utils_begin(alu_item)
    `uvm_field_int(src_A,      UVM_ALL_ON | UVM_HEX)
    `uvm_field_int(src_B,      UVM_ALL_ON | UVM_HEX)
    `uvm_field_int(alu_op,     UVM_ALL_ON | UVM_BIN)
    `uvm_field_int(alu_result, UVM_ALL_ON | UVM_HEX)
    `uvm_field_int(alu_zero,   UVM_ALL_ON | UVM_BIN)
  `uvm_object_utils_end

  constraint c_valid_alu_op {
    alu_op dist {
      `ALU_OP_ADD  := 10, `ALU_OP_SUB  := 10,
      `ALU_OP_AND  := 8,  `ALU_OP_OR   := 8,  `ALU_OP_XOR  := 8,
      `ALU_OP_SLT  := 10, `ALU_OP_SLTU := 10,
      `ALU_OP_SLL  := 8,  `ALU_OP_SRL  := 8,  `ALU_OP_SRA  := 8,
      `ALU_OP_ABJ  := 6,  `ALU_OP_BPA  := 6,  `ALU_OP_NOP  := 5,
      4'b1011      := 3  // Default invalid case
    };
  }

  constraint c_corner_operand {
    if (alu_op inside {`ALU_OP_SLL, `ALU_OP_SRL, `ALU_OP_SRA}) {
      src_B dist {[0:31] := 80, [32:32'hFFFF_FFFF] :/ 20};
    }
    if (alu_op inside {`ALU_OP_SUB, `ALU_OP_XOR, `ALU_OP_SLT, `ALU_OP_SLTU}) {
      src_A dist {src_B := 20, [0:32'hFFFF_FFFF] :/ 80};
    }
  }

  function new(string name = "alu_item");
    super.new(name);
  endfunction
endclass
