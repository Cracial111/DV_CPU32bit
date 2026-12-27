`timescale 1ns/1ps

interface tb_pc_plus4_if (input logic clk);

    logic [31:0] pc;           // DUT input
    logic [31:0] pc_plus_4;    // DUT output

    // Unit level (ACTIVE agent): testbench-only strobe triggered by the driver once the
    // combinational output has settled.
    event sample_ev;

    // CPU level (PASSIVE agent): nobody drives the DUT, the monitor samples every clock edge,
    // just BEFORE the edge (values settled during the previous cycle).
    clocking mon_cb @(posedge clk);
        default input #1step;
        input pc;
        input pc_plus_4;
    endclocking

endinterface
