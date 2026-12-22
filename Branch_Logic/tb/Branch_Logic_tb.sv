// ============================================================================
// Branch_Logic/Branch_Logic_tb.sv
// ============================================================================
`timescale 1ns/1ps
`include "uvm_macros.svh"
import uvm_pkg::*;
`include "modules/headers/branch.vh"

`include "branch_if.sv"
`include "Branch_Logic_model.sv"
`include "branch_item.sv"
`include "branch_driver.sv"
`include "branch_monitor.sv"
`include "branch_cov.sv"
`include "branch_agent.sv"
`include "branch_scoreboard.sv"
`include "branch_vplan_seq.sv"
`include "branch_env.sv"
`include "branch_test.sv"

module Branch_Logic_tb;
  logic clk = 0;
  always #5 clk = ~clk;

  branch_if vif_inst(.clk(clk));

  Branch_Logic dut (
    .branch                 (vif_inst.branch),
    .branch_estimation      (vif_inst.branch_estimation),
    .alu_zero               (vif_inst.alu_zero),
    .funct3                 (vif_inst.funct3),
    .pc                     (vif_inst.pc),
    .imm                    (vif_inst.imm),
    .branch_taken           (vif_inst.branch_taken),
    .branch_target_actual   (vif_inst.branch_target_actual),
    .branch_prediction_miss (vif_inst.branch_prediction_miss)
  );

  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, Branch_Logic_tb);

    uvm_config_db#(virtual branch_if)::set(null, "*", "vif", vif_inst);
    run_test("branch_test");
  end
endmodule
