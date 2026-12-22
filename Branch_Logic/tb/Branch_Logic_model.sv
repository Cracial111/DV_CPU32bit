// ============================================================================
// Branch_Logic/Branch_Logic_model.sv
// ============================================================================
class Branch_Logic_model;
  protected logic        exp_taken;
  protected logic [31:0] exp_target;
  protected logic        exp_miss;

  function void predict(
    logic        branch,
    logic        branch_estimation,
    logic        alu_zero,
    logic [2:0]  funct3,
    logic [31:0] pc,
    logic [31:0] imm
  );
    if (branch) begin
      case (funct3)
        `BRANCH_BEQ:  exp_taken = alu_zero;
        `BRANCH_BNE:  exp_taken = ~alu_zero;
        `BRANCH_BLT:  exp_taken = ~alu_zero;
        `BRANCH_BGE:  exp_taken = alu_zero;
        `BRANCH_BLTU: exp_taken = ~alu_zero;
        `BRANCH_BGEU: exp_taken = alu_zero;
        default:      exp_taken = 1'b0;
      endcase

      exp_miss   = (branch_estimation != exp_taken);
      exp_target = exp_taken ? (pc + imm) : (pc + 32'd4);
    end else begin
      exp_taken  = 1'b0;
      exp_target = 32'b0;
      exp_miss   = 1'b0;
    end
  endfunction

  function logic        get_taken();  return exp_taken;  endfunction
  function logic [31:0] get_target(); return exp_target; endfunction
  function logic        get_miss();   return exp_miss;   endfunction
endclass
