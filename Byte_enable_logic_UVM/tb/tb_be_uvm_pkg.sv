package be_uvm_pkg;

    import uvm_pkg::*;
    `include "uvm_macros.svh"
    `include "load.vh"
    `include "store.vh"

    `include "tb_be_predictor.sv"
    `include "tb_be_seq_item.sv"
    `include "tb_be_sequence.sv"
    `include "tb_be_driver.sv"
    `include "tb_be_monitor.sv"
    `include "tb_be_scoreboard.sv"
    `include "tb_be_coverage.sv"
    `include "tb_be_agent.sv"
    `include "tb_be_env.sv"
    `include "tb_be_test.sv"

endpackage
