// Base: chứa hàm send() dùng chung cho mọi sequence
class cu_base_sequence extends uvm_sequence #(cu_seq_item);

    `uvm_object_utils(cu_base_sequence)

    function new(string name = "cu_base_sequence");
        super.new(name);
    endfunction

    task send(logic [6:0] op, logic [2:0] f3, logic [2:0] ready = 3'b111);
        cu_seq_item item = cu_seq_item::type_id::create("item");
        start_item(item);
        item.in.opcode = op;
        item.in.funct3 = f3;
        {item.in.write_done, item.in.trap_done, item.in.csr_ready} = ready;
        finish_item(item);
    endtask

    // SYSTEM funct3=100 là reserved, được test riêng
    function bit is_reserved(logic [6:0] op, logic [2:0] f3);
        return (op == `OPCODE_ENVIRONMENT) && (f3 == 3'b100);
    endfunction

endclass

// Test chính: smoke -> quét cạn -> random
class cu_main_sequence extends cu_base_sequence;

    `uvm_object_utils(cu_main_sequence)

    int unsigned num_random = 2000;

    function new(string name = "cu_main_sequence");
        super.new(name);
    endfunction

    task body();
        // 1. Smoke: vài lệnh dễ đọc trên waveform
        send(`OPCODE_RTYPE, 3'b000);
        send(`OPCODE_LOAD,  3'b010);
        send(`OPCODE_STORE, 3'b010);
        send(`OPCODE_BRANCH,3'b000);

        // 2. Exhaustive: 128 opcode x 8 funct3 x 8 ready = 8192 tổ hợp
        for (int op = 0; op < 128; op++)
            for (int f3 = 0; f3 < 8; f3++)
                for (int r = 0; r < 8; r++)
                    if (!is_reserved(op[6:0], f3[2:0]))
                        send(op[6:0], f3[2:0], r[2:0]);

        // 3. Random: đổi thứ tự chuyển tiếp để bắt latch / giá trị cũ bị giữ lại
        repeat (num_random) begin
            logic [6:0] op = $urandom_range(127, 0);
            logic [2:0] f3 = $urandom_range(7, 0);
            logic [2:0] r  = $urandom_range(7, 0);
            if (!is_reserved(op, f3))
                send(op, f3, r);
        end
    endtask

endclass

// Test riêng cho encoding reserved
class cu_reserved_sequence extends cu_base_sequence;

    `uvm_object_utils(cu_reserved_sequence)

    function new(string name = "cu_reserved_sequence");
        super.new(name);
    endfunction

    task body();
        for (int r = 0; r < 8; r++)
            send(`OPCODE_ENVIRONMENT, 3'b100, r[2:0]);
    endtask

endclass
