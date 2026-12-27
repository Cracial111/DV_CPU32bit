`timescale 1ns/1ps

module tb_pc_plus4;

    import uvm_pkg::*;
    import tb_pc_plus4_uvm_pkg::*;

    logic clk = 1'b0;
    always #5 clk = ~clk;      // only used by the monitor in PASSIVE mode (unit level: unused)

    tb_pc_plus4_if pc_if (clk);

    PCPlus4 dut (
        .pc        (pc_if.pc),
        .pc_plus_4 (pc_if.pc_plus_4)
    );

    initial begin
        uvm_config_db#(virtual tb_pc_plus4_if)::set(null, "*", "vif", pc_if);

        run_test("pc_plus4_test");
    end

endmodule
