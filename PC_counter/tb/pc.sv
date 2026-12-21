`timescale 1ns/1ps

module tb_pc_counter;

    import uvm_pkg::*;
    import tb_pc_counter_uvm_pkg::*;

    logic clk = 0;
    always #5 clk = ~clk;                 // 10 ns period

    tb_pc_counter_if pc_if (clk);

    ProgramCounter dut (
        .clk     (clk),
        .reset   (pc_if.reset),
        .next_pc (pc_if.next_pc),
        .pc      (pc_if.pc)
    );

    initial begin
        pc_if.reset   = 1'b0;
        pc_if.next_pc = 32'h0;

        uvm_config_db#(virtual tb_pc_counter_if)::set(null, "*", "vif", pc_if);

        run_test("pc_counter_test");
    end

endmodule
