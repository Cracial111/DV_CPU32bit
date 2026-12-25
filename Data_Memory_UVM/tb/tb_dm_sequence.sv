class dm_base_sequence extends uvm_sequence #(dm_seq_item);

    `uvm_object_utils(dm_base_sequence)

    localparam logic [31:0] RAM_BASE = 32'h1000_0000;

    function new(string name = "dm_base_sequence");
        super.new(name);
    endfunction

    task send(bit ce, bit we, logic [31:0] a, logic [31:0] wd = 0,
              logic [3:0] m = 4'hF, logic [31:0] rom = $urandom());
        dm_seq_item item = dm_seq_item::type_id::create("item");
        start_item(item);
        item.in.clk_enable    = ce;
        item.in.write_enable  = we;
        item.in.address       = a;
        item.in.write_data    = wd;
        item.in.write_mask    = m;
        item.in.rom_read_data = rom;
        finish_item(item);
    endtask

    task wr(logic [31:0] a, logic [31:0] wd, logic [3:0] m = 4'hF);
        send(1, 1, a, wd, m);
    endtask

    task rd(logic [31:0] a);
        send(1, 0, a, $urandom());   // write_data rác: phải bị bỏ qua khi we=0
    endtask

endclass

// ---------------- Test chính ----------------
class dm_main_sequence extends dm_base_sequence;

    `uvm_object_utils(dm_main_sequence)

    int unsigned num_random = 5000;

    localparam logic [31:0] BOUNDARY [7] = '{
        32'h0000_0000, 32'h0000_FFFC, 32'h0001_0000, 32'h0FFF_FFFC,
        32'h1000_0000, 32'h1000_7FFC, 32'h1001_0000 };


    function new(string name = "dm_main_sequence");
        super.new(name);
    endfunction

    // Địa chỉ ngẫu nhiên, KHÔNG rơi vào vùng 0x1000_8000~0x1000_FFFF (test riêng)
    function logic [31:0] rand_addr();
        int p = $urandom_range(99, 0);
        logic [31:0] a;
        if (p < 60)       a = RAM_BASE + 4 * $urandom_range(15, 0) + $urandom_range(3, 0); // "hot" words
        else if (p < 80)  a = RAM_BASE + $urandom_range(32'h7FFF, 0);
        else if (p < 90)  a = $urandom_range(32'hFFFF, 0);                                 // ROM
        else begin
            a = $urandom();                                                                // unmapped
            if (a[31:16] == 16'h1000) a[16] = 1'b1;
        end
        return a;
    endfunction

    task body();
        logic [31:0] a;

        // 1. Smoke: ghi, đọc lại
        wr(RAM_BASE + 32'h100, 32'hDEADBEEF);
        rd(RAM_BASE + 32'h100);

        // 2. Mask sweep: 16 giá trị mask trên nền 0xFFFFFFFF
        for (int m = 0; m < 16; m++) begin
            wr(RAM_BASE + 32'h200, 32'hFFFFFFFF, 4'hF);
            wr(RAM_BASE + 32'h200, 32'h12345678, m[3:0]);
            rd(RAM_BASE + 32'h200);
        end

        // 3. Ranh giới decode (ghi rồi đọc lại)
        foreach (BOUNDARY[i]) begin
            wr(BOUNDARY[i], 32'hA5A5_0000 + i);
            rd(BOUNDARY[i]);
        end

        // 4. Gating: ce=0 hoặc we=0 thì KHÔNG được ghi
        wr(RAM_BASE + 32'h300, 32'h11111111);
        send(0, 1, RAM_BASE + 32'h300, 32'h22222222, 4'hF);   // clk_enable = 0
        rd(RAM_BASE + 32'h300);
        send(1, 0, RAM_BASE + 32'h300, 32'h33333333, 4'hF);   // write_enable = 0
        rd(RAM_BASE + 32'h300);
        send(0, 0, RAM_BASE + 32'h300, 32'h44444444, 4'hF);
        rd(RAM_BASE + 32'h300);

        // 5. Ghi ROM/unmapped không được làm gì cả; đọc ROM trả rom_read_data
        wr(32'h0000_0040, 32'hBAD0BAD0);
        rd(32'h0000_0040);
        wr(32'h2000_0000, 32'hBAD1BAD1);
        rd(32'h2000_0000);

        // 6. Quét toàn mảng: mỗi word một giá trị riêng, bit [1:0] địa chỉ đổi liên tục
        for (int w = 0; w < 8192; w++)
            wr(RAM_BASE + 4*w + (w % 4), w * 32'h9E3779B1 ^ 32'hC0FFEE00);
        for (int w = 0; w < 8192; w++)
            rd(RAM_BASE + 4*w + ((w + 1) % 4));

        // 7. Random hỗn hợp
        repeat (num_random) begin
            a = rand_addr();
            send($urandom_range(9, 0) != 0,           // ce = 1 phần lớn thời gian
                 $urandom_range(1, 0),                // we
                 a, $urandom(),
                 ($urandom_range(1, 0)) ? 4'hF : $urandom_range(15, 0));
        end
    endtask

endclass

// ---------------- Vùng 0x1000_8000 ~ 0x1000_FFFF ----------------
// RTL chỉ so address[31:16] == 0x1000 nên 64KB đều "trúng RAM" và gập về 32KB.
// Theo spec, phần trên 0x1000_7FFF là unmapped (đọc 0, ghi bị bỏ qua).
class dm_alias_sequence extends dm_base_sequence;

    `uvm_object_utils(dm_alias_sequence)

    function new(string name = "dm_alias_sequence");
        super.new(name);
    endfunction

    task body();
        wr(RAM_BASE, 32'hCAFE0001);
        rd(32'h1000_8000);             // spec: 0, RTL: thấy 0xCAFE0001 (alias)
        wr(32'h1000_8004, 32'hCAFE0002);
        rd(RAM_BASE + 4);              // spec: 0, RTL: bị ghi đè
        rd(32'h1000_FFFC);
    endtask

endclass
