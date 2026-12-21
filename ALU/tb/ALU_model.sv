// ============================================================================
// ALU/ALU_model.sv
// ============================================================================
class ALU_model;
  protected logic [31:0] src_A;
  protected logic [31:0] src_B;
  protected logic [3:0]  alu_op;
  protected logic [31:0] alu_result_expected;
  protected logic        alu_zero_expected;

  function new();
    src_A               = 32'd0;
    src_B               = 32'd0;
    alu_op              = `ALU_OP_NOP;
    alu_result_expected = 32'd0;
    alu_zero_expected   = 1'b1;
  endfunction

  function void set_operands(logic [31:0] a, logic [31:0] b, logic [3:0] op);
    this.src_A  = a;
    this.src_B  = b;
    this.alu_op = op;
    predict_alu();
  endfunction

  protected function void predict_alu();
    case (alu_op)
      `ALU_OP_ADD:  alu_result_expected = src_A + src_B;
      `ALU_OP_SUB:  alu_result_expected = src_A - src_B;
      `ALU_OP_AND:  alu_result_expected = src_A & src_B;
      `ALU_OP_OR:   alu_result_expected = src_A | src_B;
      `ALU_OP_XOR:  alu_result_expected = src_A ^ src_B;
      `ALU_OP_SLT:  alu_result_expected = ($signed(src_A) < $signed(src_B)) ? 32'd1 : 32'd0;
      `ALU_OP_SLTU: alu_result_expected = (src_A < src_B) ? 32'd1 : 32'd0;
      `ALU_OP_SLL:  alu_result_expected = src_A << src_B;
      `ALU_OP_SRL:  alu_result_expected = src_A >> src_B;
      `ALU_OP_SRA:  alu_result_expected = $signed(src_A) >>> src_B;
      `ALU_OP_ABJ:  alu_result_expected = src_B & (~src_A);
      `ALU_OP_BPA:  alu_result_expected = src_A;
      `ALU_OP_NOP:  alu_result_expected = 32'd0;
      default:      alu_result_expected = 32'd0;
    endcase
    alu_zero_expected = (alu_result_expected == 32'd0);
  endfunction

  function logic [31:0] get_alu_result_expected();
    return alu_result_expected;
  endfunction

  function logic get_alu_zero_expected();
    return alu_zero_expected;
  endfunction
endclass
