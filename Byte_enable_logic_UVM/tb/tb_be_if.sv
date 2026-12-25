// ByteEnableLogic là mạch tổ hợp: clk chỉ là mốc thời gian của testbench.
interface be_if(input logic clk, input logic rst_n);

    logic        valid;

    // DUT inputs
    logic        memory_read, memory_write;
    logic [2:0]  funct3;
    logic [1:0]  address;                  // chỉ 2 bit thấp của địa chỉ
    logic [31:0] register_file_read_data;  // dữ liệu rs2 (cho STORE)
    logic [31:0] data_memory_read_data;    // dữ liệu từ memory (cho LOAD)

    // DUT outputs
    logic [31:0] register_file_write_data; // về RF (LOAD)
    logic [31:0] data_memory_write_data;   // về memory (STORE)
    logic [3:0]  write_mask;

    clocking drv_cb @(posedge clk);
        default output #0;
        output valid, memory_read, memory_write, funct3, address,
               register_file_read_data, data_memory_read_data;
    endclocking

    clocking mon_cb @(posedge clk);
        default input #1step;
        input valid, memory_read, memory_write, funct3, address,
              register_file_read_data, data_memory_read_data,
              register_file_write_data, data_memory_write_data, write_mask;
    endclocking

    // ---------- SVA ----------
    a_outputs_known: assert property (@(posedge clk) disable iff (!rst_n)
        valid |-> !$isunknown({register_file_write_data, data_memory_write_data, write_mask}))
        else $error("[be_if] output X/Z");

    // Mask khác 0 mà không phải STORE nghĩa là có thể ghi nhầm vào memory
    a_mask_only_on_write: assert property (@(posedge clk) disable iff (!rst_n)
        valid && (write_mask != 4'b0) |-> memory_write && !memory_read)
        else $error("[be_if] write_mask != 0 while not a store");

endinterface
