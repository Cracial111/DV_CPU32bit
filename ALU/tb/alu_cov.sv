// ============================================================================
// ALU/alu_cov.sv
// ============================================================================
class alu_cov extends uvm_subscriber #(alu_item);
  `uvm_component_utils(alu_cov)
  alu_item tr;

  covergroup cg_alu;
    cp_alu_op: coverpoint tr.alu_op {
      bins op_add  = {`ALU_OP_ADD};
      bins op_sub  = {`ALU_OP_SUB};
      bins op_and  = {`ALU_OP_AND};
      bins op_or   = {`ALU_OP_OR};
      bins op_xor  = {`ALU_OP_XOR};
      bins op_slt  = {`ALU_OP_SLT};
      bins op_sltu = {`ALU_OP_SLTU};
      bins op_sll  = {`ALU_OP_SLL};
      bins op_srl  = {`ALU_OP_SRL};
      bins op_sra  = {`ALU_OP_SRA};
      bins op_abj  = {`ALU_OP_ABJ};
      bins op_bpa  = {`ALU_OP_BPA};
      bins op_nop  = {`ALU_OP_NOP};
      bins op_def  = default;
    }
    cp_zero: coverpoint tr.alu_zero {
      bins zero_0 = {1'b0};
      bins zero_1 = {1'b1};
    }
    cp_sign_a: coverpoint tr.src_A[31] {
      bins pos_a = {1'b0};
      bins neg_a = {1'b1};
    }
    cp_sign_b: coverpoint tr.src_B[31] {
      bins pos_b = {1'b0};
      bins neg_b = {1'b1};
    }
    cross_op_x_zero: cross cp_alu_op, cp_zero {
      ignore_bins ig_nop_zero0 = binsof(cp_alu_op.op_nop) && binsof(cp_zero.zero_0);
    }
    cross_op_x_sign: cross cp_alu_op, cp_sign_a, cp_sign_b;
  endgroup

  function new(string name = "alu_cov", uvm_component parent = null);
    super.new(name, parent);
    cg_alu = new();
  endfunction

  function void write(alu_item t);
    tr = t;
    cg_alu.sample();
  endfunction
endclass
