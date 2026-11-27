`timescale 1ns/1ps

module tb_decoder;

    import uvm_pkg::*;
    import decoder_uvm_pkg::*;

    logic clk = 0;
    logic rst_n;

    // Clock chu kỳ 10 ns
    always #5 clk = ~clk;

    // Reset đồng bộ: giữ 3 chu kỳ rồi nhả
    initial begin
        rst_n = 0;
        repeat (3) @(posedge clk);
        #1 rst_n = 1;
    end

    // Interface kết nối testbench với DUT
    decoder_if vif(clk, rst_n);

    // Design Under Test
    Instruction_Decoder dut (
        .instruction (vif.instruction),
        .opcode      (vif.opcode),
        .funct3      (vif.funct3),
        .funct7      (vif.funct7),
        .rs1         (vif.rs1),
        .rs2         (vif.rs2),
        .rd          (vif.rd),
        .raw_imm     (vif.raw_imm)
    );

    initial begin
        // Thu hẹp scope: chỉ agent (driver + monitor) được truy cập vif
        uvm_config_db#(virtual decoder_if)::set(
            null, "uvm_test_top.env.agent*", "vif", vif
        );

        run_test("decoder_test");
    end

endmodule
