`timescale 1ns/1ps

interface tb_pc_counter_if (input logic clk);

    logic        reset;
    logic [31:0] next_pc;
    logic [31:0] pc;

    // Monitor clocking block.
    // "#1step" => every value is sampled in the Preponed region, i.e. the value
    // that existed JUST BEFORE the clock edge (no race with the DUT's NBA update).
    clocking mon_cb @(posedge clk);
        default input #1step;
        input reset;
        input next_pc;
        input pc;
    endclocking

endinterface
