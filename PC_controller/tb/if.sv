`timescale 1ns/1ps

interface tb_pc_controller_if;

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

    // Testbench-only strobe (NOT connected to the DUT): the driver triggers it once per
    // transaction after the combinational output has settled.
    event sample_ev;

endinterface
