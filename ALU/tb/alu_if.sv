// ============================================================================
// ALU/alu_if.sv
// ============================================================================
interface alu_if(input logic clk);
  logic [31:0] src_A;
  logic [31:0] src_B;
  logic [3:0]  alu_op;
  logic [31:0] alu_result;
  logic        alu_zero;

  clocking drv_cb @(posedge clk);
    output src_A, src_B, alu_op;
  endclocking

  clocking mon_cb @(negedge clk);
    input src_A, src_B, alu_op, alu_result, alu_zero;
  endclocking
endinterface
