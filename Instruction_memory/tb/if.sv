`timescale 1ns/1ps

interface tb_instruction_memory_if;

    // DUT inputs
    logic [31:0] pc;
    logic [31:0] rom_address;

    // DUT outputs
    logic [31:0] instruction;
    logic [31:0] rom_read_data;

    // Testbench-only strobe (NOT connected to the DUT): triggered once per transaction
    // after the combinational outputs have settled.
    event sample_ev;

endinterface
