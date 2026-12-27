`timescale 1ns/1ps

interface tb_instruction_memory_if (input logic clk);

    // DUT inputs
    logic [31:0] pc;
    logic [31:0] rom_address;

    // DUT outputs
    logic [31:0] instruction;
    logic [31:0] rom_read_data;

    // Unit level (ACTIVE agent): testbench-only strobe triggered by the driver once the
    // combinational outputs have settled.
    event sample_ev;

    // CPU level (PASSIVE agent): sample every clock edge, just BEFORE the edge.
    clocking mon_cb @(posedge clk);
        default input #1step;
        input pc, rom_address, instruction, rom_read_data;
    endclocking

endinterface
