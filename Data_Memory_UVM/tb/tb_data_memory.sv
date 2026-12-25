`timescale 1ns/1ps

module tb_data_memory;

    import uvm_pkg::*;
    import dm_uvm_pkg::*;

    logic clk = 0;
    logic rst_n;

    always #5 clk = ~clk;

    initial begin
        rst_n = 0;
        repeat (3) @(posedge clk);
        #1 rst_n = 1;
    end

    dm_if vif(clk, rst_n);

    DataMemory dut (
        .clk             (clk),
        .clk_enable      (vif.clk_enable),
        .write_enable    (vif.write_enable),
        .address         (vif.address),
        .write_data      (vif.write_data),
        .write_mask      (vif.write_mask),
        .rom_read_data   (vif.rom_read_data),
        .rom_address     (vif.rom_address),
        .read_data       (vif.read_data),
        .written_data    (vif.written_data),
        .written_address (vif.written_address)
    );

    initial begin
        uvm_config_db#(virtual dm_if)::set(null, "uvm_test_top.env.agent*", "vif", vif);
        run_test("dm_test");
    end

endmodule
