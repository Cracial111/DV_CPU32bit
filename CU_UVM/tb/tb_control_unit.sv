`timescale 1ns/1ps

module tb_control_unit;

    import uvm_pkg::*;
    import cu_uvm_pkg::*;

    logic clk = 0;
    logic rst_n;

    always #5 clk = ~clk;

    initial begin
        rst_n = 0;
        repeat (3) @(posedge clk);
        #1 rst_n = 1;
    end

    cu_if vif(clk, rst_n);

    ControlUnit dut (
        .write_done                      (vif.write_done),
        .trap_done                       (vif.trap_done),
        .csr_ready                       (vif.csr_ready),
        .opcode                          (vif.opcode),
        .funct3                          (vif.funct3),
        .jump                            (vif.jump),
        .branch                          (vif.branch),
        .alu_src_A_select                (vif.alu_src_A_select),
        .alu_src_B_select                (vif.alu_src_B_select),
        .csr_write_enable                (vif.csr_write_enable),
        .register_file_write             (vif.register_file_write),
        .register_file_write_data_select (vif.register_file_write_data_select),
        .memory_read                     (vif.memory_read),
        .memory_write                    (vif.memory_write),
        .pc_stall                        (vif.pc_stall)
    );

    initial begin
        uvm_config_db#(virtual cu_if)::set(null, "uvm_test_top.env.agent*", "vif", vif);
        run_test("cu_test");     // +UVM_TESTNAME=... sẽ ghi đè
    end

endmodule
