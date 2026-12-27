`timescale 1ns/1ps

module tb_pc_controller;

    import uvm_pkg::*;
    import tb_pc_controller_uvm_pkg::*;

    logic clk = 1'b0;
    always #5 clk = ~clk;      // only used by the monitor in PASSIVE mode (unit level: unused)

    tb_pc_controller_if pc_if (clk);

    PCController dut (
        .jump                   (pc_if.jump),
        .branch_estimation      (pc_if.branch_estimation),
        .branch_prediction_miss (pc_if.branch_prediction_miss),
        .trapped                (pc_if.trapped),
        .pc                     (pc_if.pc),
        .jump_target            (pc_if.jump_target),
        .branch_target          (pc_if.branch_target),
        .branch_target_actual   (pc_if.branch_target_actual),
        .trap_target            (pc_if.trap_target),
        .pc_stall               (pc_if.pc_stall),
        .next_pc                (pc_if.next_pc)
    );

    initial begin
        uvm_config_db#(virtual tb_pc_controller_if)::set(null, "*", "vif", pc_if);

        run_test("pc_controller_test");
    end

endmodule
