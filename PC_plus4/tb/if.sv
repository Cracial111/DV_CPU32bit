`timescale 1ns/1ps

interface tb_pc_plus4_if;

    logic [31:0] pc;           // DUT input
    logic [31:0] pc_plus_4;    // DUT output

    // Testbench-only strobe (NOT connected to the DUT).
    // The driver triggers it once per transaction, after the combinational output has
    // settled, so the monitor also samples repeated identical pc values.
    event sample_ev;

endinterface
