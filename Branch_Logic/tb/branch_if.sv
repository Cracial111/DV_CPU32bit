// ============================================================================
// Branch_Logic/branch_if.sv
// ============================================================================
interface branch_if(input logic clk);
  logic        branch;
  logic        branch_estimation;
  logic        alu_zero;
  logic [2:0]  funct3;
  logic [31:0] pc;
  logic [31:0] imm;

  logic        branch_taken;
  logic [31:0] branch_target_actual;
  logic        branch_prediction_miss;

  clocking drv_cb @(posedge clk);
    output branch, branch_estimation, alu_zero, funct3, pc, imm;
  endclocking

  clocking mon_cb @(negedge clk);
    input branch, branch_estimation, alu_zero, funct3, pc, imm;
    input branch_taken, branch_target_actual, branch_prediction_miss;
  endclocking
endinterface
