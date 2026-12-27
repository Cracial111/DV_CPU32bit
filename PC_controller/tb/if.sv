`timescale 1ns/1ps

interface tb_pc_controller_if (input logic clk);

    // DUT inputs (names identical to the PCController ports)
    logic        jump;
    logic        branch_estimation;
    logic        branch_prediction_miss;
    logic        trapped;
    logic        pc_stall;
    logic [31:0] pc;
    logic [31:0] jump_target;
    logic [31:0] branch_target;
    logic [31:0] branch_target_actual;
    logic [31:0] trap_target;

    // DUT output
    logic [31:0] next_pc;

    // Unit level (ACTIVE agent): testbench-only strobe triggered by the driver once the
    // combinational output has settled.
    event sample_ev;

    // CPU level (PASSIVE agent): sample every clock edge, just BEFORE the edge.
    clocking mon_cb @(posedge clk);
        default input #1step;
        input pc_stall, trapped, jump, branch_prediction_miss, branch_estimation;
        input pc, jump_target, branch_target, branch_target_actual, trap_target;
        input next_pc;
    endclocking

endinterface
