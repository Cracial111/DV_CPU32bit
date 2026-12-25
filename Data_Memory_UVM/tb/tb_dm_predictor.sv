// REFERENCE MODEL của DataMemory. Không biết UVM/interface, nhưng CÓ TRẠNG THÁI
// (một mảng nhớ) vì DUT có trạng thái.
//
// Quy ước thời gian (quan trọng nhất của block này):
//   step(i) được gọi theo THỨ TỰ giao dịch. Nó trả về output DUT phải có
//   ngay TRƯỚC cạnh clock chốt giao dịch i, rồi mới cập nhật trạng thái.
//   - read_data: bất đồng bộ, thấy nội dung TRƯỚC khi ghi của giao dịch i
//   - written_*: thanh ghi, chỉ đổi khi có một lần ghi hiệu lực, nên phản ánh
//                lần ghi gần nhất của các giao dịch TRƯỚC i

typedef struct packed {
    logic        clk_enable;
    logic        write_enable;
    logic [31:0] address;
    logic [31:0] write_data;
    logic [3:0]  write_mask;
    logic [31:0] rom_read_data;
} dm_in_t;

typedef struct packed {
    logic [31:0] rom_address;
    logic [31:0] read_data;
    logic [31:0] written_data;
    logic [31:0] written_address;
} dm_out_t;

class dm_predictor;

    // Theo spec/comment RTL: RAM 32KB tại 0x1000_0000 ~ 0x1000_7FFF, ROM 64KB tại 0x0000_0000
    localparam logic [31:0] RAM_BASE = 32'h1000_0000;
    localparam logic [31:0] RAM_END  = 32'h1000_7FFF;

    protected bit [31:0] mem [int unsigned];   // sparse, chưa ghi = 0
    protected logic [31:0] last_wd = 0;
    protected logic [31:0] last_wa = 0;

    static function bit in_ram(logic [31:0] a);
        return (a >= RAM_BASE) && (a <= RAM_END);
    endfunction

    static function bit in_rom(logic [31:0] a);
        return (a[31:16] == 16'h0000);
    endfunction

    static function int unsigned word_idx(logic [31:0] a);
        return (a - RAM_BASE) >> 2;
    endfunction

    function dm_out_t step(dm_in_t i);
        dm_out_t     o;
        int unsigned idx;
        bit [31:0]   old_w, ext, new_w;

        // ---- 1. Output hiện tại (trước cạnh clock) ----
        o.rom_address     = i.address;
        o.written_data    = last_wd;
        o.written_address = last_wa;

        if (in_ram(i.address)) begin
            idx       = word_idx(i.address);
            o.read_data = mem.exists(idx) ? mem[idx] : 32'h0;
        end
        else if (in_rom(i.address))
            o.read_data = i.rom_read_data;
        else
            o.read_data = 32'h0;

        // ---- 2. Cập nhật trạng thái (cạnh clock) ----
        if (i.clk_enable && i.write_enable && in_ram(i.address)) begin
            idx   = word_idx(i.address);
            old_w = mem.exists(idx) ? mem[idx] : 32'h0;
            ext   = {{8{i.write_mask[3]}}, {8{i.write_mask[2]}},
                     {8{i.write_mask[1]}}, {8{i.write_mask[0]}}};
            new_w = (old_w & ~ext) | (i.write_data & ext);
            mem[idx] = new_w;
            last_wd  = new_w;
            last_wa  = idx;
        end

        return o;
    endfunction

endclass
