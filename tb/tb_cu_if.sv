// ControlUnit là mạch tổ hợp, không có clock. clk ở đây chỉ để testbench
// có mốc thời gian: driver lái ở cạnh lên, monitor lấy mẫu ngay trước cạnh kế tiếp.
interface cu_if(input logic clk, input logic rst_n);

    logic       valid;          // chỉ thuộc testbench, DUT không có cổng này

    // DUT inputs
    logic       write_done, trap_done, csr_ready;
    logic [6:0] opcode;
    logic [2:0] funct3;

    // DUT outputs
    logic       jump, branch;
    logic [1:0] alu_src_A_select;
    logic [2:0] alu_src_B_select;
    logic       csr_write_enable, register_file_write;
    logic [2:0] register_file_write_data_select;
    logic       memory_read, memory_write, pc_stall;

    clocking drv_cb @(posedge clk);
        default output #0;
        output valid, write_done, trap_done, csr_ready, opcode, funct3;
    endclocking

    clocking mon_cb @(posedge clk);
        default input #1step;
        input valid, write_done, trap_done, csr_ready, opcode, funct3;
        input jump, branch, alu_src_A_select, alu_src_B_select, csr_write_enable,
              register_file_write, register_file_write_data_select,
              memory_read, memory_write, pc_stall;
    endclocking

    // ---------- SVA: các luật phải LUÔN đúng, độc lập với scoreboard ----------
    a_outputs_known: assert property (@(posedge clk) disable iff (!rst_n)
        valid |-> !$isunknown({jump, branch, alu_src_A_select, alu_src_B_select,
                               csr_write_enable, register_file_write,
                               register_file_write_data_select,
                               memory_read, memory_write, pc_stall}))
        else $error("[cu_if] output X/Z");

    a_mem_mutex: assert property (@(posedge clk) disable iff (!rst_n)
        valid |-> !(memory_read && memory_write))
        else $error("[cu_if] memory_read and memory_write both 1");

    a_flow_mutex: assert property (@(posedge clk) disable iff (!rst_n)
        valid |-> !(jump && branch))
        else $error("[cu_if] jump and branch both 1");

endinterface
