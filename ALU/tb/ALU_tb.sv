// ============================================================================
// ALU/ALU_tb.sv
// ============================================================================
`timescale 1ns/1ps
`include "uvm_macros.svh"
import uvm_pkg::*;
`include "modules/headers/alu_op.vh"

`include "alu_if.sv"
`include "ALU_model.sv"
`include "alu_item.sv"
`include "alu_driver.sv"
`include "alu_monitor.sv"
`include "alu_cov.sv"
`include "alu_agent.sv"
`include "alu_scoreboard.sv"
`include "alu_vplan_seq.sv"
`include "alu_env.sv"
`include "alu_test.sv"

module ALU_tb;
  logic clk = 0;
  always #5 clk = ~clk;

  // Khai báo interface trực tiếp
  alu_if vif_inst(.clk(clk));

  // Nối thẳng 5 cổng DUT ALU vào interface
  ALU alu (
    .src_A      (vif_inst.src_A),
    .src_B      (vif_inst.src_B),
    .alu_op     (vif_inst.alu_op),
    .alu_result (vif_inst.alu_result),
    .alu_zero   (vif_inst.alu_zero)
  );

  initial begin
    $dumpfile("dump.vcd");
    $dumpvars(0, ALU_tb);

    uvm_config_db#(virtual alu_if)::set(null, "*", "vif", vif_inst);
    run_test("alu_test");
  end
endmodule
