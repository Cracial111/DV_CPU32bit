// DataMemory có clock thật (ghi đồng bộ, đọc bất đồng bộ).
interface dm_if(input logic clk, input logic rst_n);

    logic        valid;

    // DUT inputs
    logic        clk_enable, write_enable;
    logic [31:0] address, write_data;
    logic [3:0]  write_mask;
    logic [31:0] rom_read_data;

    // DUT outputs
    logic [31:0] rom_address, read_data, written_data, written_address;

    // Driver lái ngay sau posedge. DUT chốt giá trị đó ở posedge KẾ TIẾP.
    clocking drv_cb @(posedge clk);
        default output #0;
        output valid, clk_enable, write_enable, address, write_data, write_mask, rom_read_data;
    endclocking

    // Monitor lấy mẫu ngay TRƯỚC posedge: thấy input của giao dịch N và
    // trạng thái DUT trước khi ghi N xảy ra.
    clocking mon_cb @(posedge clk);
        default input #1step;
        input valid, clk_enable, write_enable, address, write_data, write_mask, rom_read_data,
              rom_address, read_data, written_data, written_address;
    endclocking

    a_outputs_known: assert property (@(posedge clk) disable iff (!rst_n)
        valid |-> !$isunknown({rom_address, read_data, written_data, written_address}))
        else $error("[dm_if] output X/Z");

    // rom_address là dây nối thẳng với address
    a_rom_addr_passthru: assert property (@(posedge clk) disable iff (!rst_n)
        valid |-> (rom_address === address))
        else $error("[dm_if] rom_address != address");

endinterface
