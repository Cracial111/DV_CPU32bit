class be_base_sequence extends uvm_sequence #(be_seq_item);

    `uvm_object_utils(be_base_sequence)

    function new(string name = "be_base_sequence");
        super.new(name);
    endfunction

    task send(bit rd, bit wr, logic [2:0] f3, logic [1:0] addr,
              logic [31:0] rf, logic [31:0] dm);
        be_seq_item item = be_seq_item::type_id::create("item");
        start_item(item);
        item.in.memory_read  = rd;
        item.in.memory_write = wr;
        item.in.funct3       = f3;
        item.in.addr         = addr;
        item.in.rf_data      = rf;
        item.in.dm_data      = dm;
        finish_item(item);
    endtask

    // 4 byte KHÁC NHAU, MSB từng byte bật/tắt theo m[3:0]:
    // byte khác nhau -> lỗi chọn nhầm lane bị lộ; MSB đủ tổ hợp -> sign-extend bị thử đủ
    function logic [31:0] lane_pattern(logic [31:0] base, logic [3:0] m);
        logic [31:0] p = base & 32'h7F7F_7F7F;
        for (int k = 0; k < 4; k++)
            if (m[k]) p[8*k+7] = 1'b1;
        return p;
    endfunction

endclass

class be_main_sequence extends be_base_sequence;

    `uvm_object_utils(be_main_sequence)

    int unsigned num_random = 2000;

    function new(string name = "be_main_sequence");
        super.new(name);
    endfunction

    task body();
        // 1. Smoke
        send(1, 0, `LOAD_LW,   2'b00, 32'h0, 32'hDEADBEEF);
        send(0, 1, `STORE_SW,  2'b00, 32'hCAFEF00D, 32'h0);

        // 2. Control space (3 mode x 8 funct3 x 4 addr = 96) quét cạn,
        //    mỗi tổ hợp thử nhiều mẫu dữ liệu
        for (int mode = 0; mode < 3; mode++)          // 0 idle, 1 read, 2 write
            for (int f3 = 0; f3 < 8; f3++)
                for (int a = 0; a < 4; a++) begin
                    bit rd = (mode == 1);
                    bit wr = (mode == 2);
                    for (int m = 0; m < 16; m++)
                        send(rd, wr, f3[2:0], a[1:0],
                             lane_pattern(32'h1A2B3C4D, m[3:0]),
                             lane_pattern(32'h11223344, 4'(15 - m)));
                    send(rd, wr, f3[2:0], a[1:0], 32'h0,        32'h0);
                    send(rd, wr, f3[2:0], a[1:0], 32'hFFFFFFFF, 32'hFFFFFFFF);
                    repeat (4)
                        send(rd, wr, f3[2:0], a[1:0], $urandom(), $urandom());
                end

        // 3. Random theo thứ tự lộn xộn: bắt latch / giá trị cũ bị giữ lại
        repeat (num_random) begin
            int mode = $urandom_range(2, 0);
            send(mode == 1, mode == 2, $urandom_range(7, 0), $urandom_range(3, 0),
                 $urandom(), $urandom());
        end
    endtask

endclass
