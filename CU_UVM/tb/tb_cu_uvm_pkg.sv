package cu_uvm_pkg;

    import uvm_pkg::*;
    `include "uvm_macros.svh"
    `include "opcode.vh"
    `include "csr.vh"
    `include "itype.vh"
    `include "rf_wd_select.vh"
    `include "alu_src_select.vh"

    // Thứ tự quan trọng: class phải được khai báo trước khi được dùng
    `include "tb_cu_predictor.sv"
    `include "tb_cu_seq_item.sv"
    `include "tb_cu_sequence.sv"
    `include "tb_cu_driver.sv"
    `include "tb_cu_monitor.sv"
    `include "tb_cu_scoreboard.sv"
    `include "tb_cu_coverage.sv"
    `include "tb_cu_agent.sv"
    `include "tb_cu_env.sv"
    `include "tb_cu_test.sv"

endpackage
