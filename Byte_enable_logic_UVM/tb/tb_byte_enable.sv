`timescale 1ns/1ps

module tb_byte_enable;

    import uvm_pkg::*;
    import be_uvm_pkg::*;

    logic clk = 0;
    logic rst_n;

    always #5 clk = ~clk;

    initial begin
        rst_n = 0;
        repeat (3) @(posedge clk);
        #1 rst_n = 1;
    end

    be_if vif(clk, rst_n);

    ByteEnableLogic dut (
        .memory_read              (vif.memory_read),
        .memory_write             (vif.memory_write),
        .funct3                   (vif.funct3),
        .register_file_read_data  (vif.register_file_read_data),
        .data_memory_read_data    (vif.data_memory_read_data),
        .address                  (vif.address),
        .register_file_write_data (vif.register_file_write_data),
        .data_memory_write_data   (vif.data_memory_write_data),
        .write_mask               (vif.write_mask)
    );

    initial begin
        uvm_config_db#(virtual be_if)::set(null, "uvm_test_top.env.agent*", "vif", vif);
        run_test("be_test");
    end

endmodule
