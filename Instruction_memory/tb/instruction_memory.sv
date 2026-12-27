`timescale 1ns/1ps

module tb_instruction_memory;

    import uvm_pkg::*;
    import tb_instruction_memory_uvm_pkg::*;

    logic clk = 1'b0;
    always #5 clk = ~clk;      // only used by the monitor in PASSIVE mode (unit level: unused)

    tb_instruction_memory_if pc_if (clk);

    InstructionMemory dut (
        .pc            (pc_if.pc),
        .instruction   (pc_if.instruction),
        .rom_address   (pc_if.rom_address),
        .rom_read_data (pc_if.rom_read_data)
    );

    initial begin
        uvm_config_db#(virtual tb_instruction_memory_if)::set(null, "*", "vif", pc_if);

        run_test("im_test");
    end

endmodule
