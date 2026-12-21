// =============================================================================
// Base sequence : helper task. One item = one pc value applied to the DUT.
// =============================================================================
class pc_plus4_base_seq extends uvm_sequence #(pc_plus4_seq_item);

    `uvm_object_utils(pc_plus4_base_seq)

    function new(string name = "pc_plus4_base_seq");
        super.new(name);
    endfunction

    task send(bit [31:0] pc_value);
        pc_plus4_seq_item item;
        item = pc_plus4_seq_item::type_id::create("item");
        start_item(item);
        item.pc = pc_value;
        finish_item(item);
    endtask

endclass


// =============================================================================
// Directed sequence
// =============================================================================
class pc_plus4_directed_seq extends pc_plus4_base_seq;

    `uvm_object_utils(pc_plus4_directed_seq)

    function new(string name = "pc_plus4_directed_seq");
        super.new(name);
    endfunction

    task body();
        // --- all low-bit patterns, normal additions
        send(32'h0000_0000);
        send(32'h0000_0001);
        send(32'h0000_0002);
        send(32'h0000_0003);
        send(32'h0000_0004);
        send(32'h0000_0008);
        send(32'h0000_000C);
        send(32'h0000_001C);

        // --- sign-boundary crossing (0x7FFFFFFC..0x7FFFFFFF -> result >= 0x80000000)
        send(32'h7FFF_FFFC);
        send(32'h7FFF_FFFD);
        send(32'h7FFF_FFFE);
        send(32'h7FFF_FFFF);
        send(32'h8000_0000);

        // --- 32-bit wrap-around (0xFFFFFFFC..0xFFFFFFFF -> result 0..3)
        send(32'hFFFF_FFF8);
        send(32'hFFFF_FFFB);
        send(32'hFFFF_FFFC);
        send(32'hFFFF_FFFD);
        send(32'hFFFF_FFFE);
        send(32'hFFFF_FFFF);

        // --- carry chain of every length: (1<<k) - 4 -> pc + 4 = 1<<k
        for (int k = 2; k < 32; k++) send((32'h1 << k) - 32'd4);

        // --- walking ones / walking zeros : every input bit toggles both ways
        send(32'h0000_0000);
        for (int i = 0; i < 32; i++) send(32'h1 << i);
        for (int i = 0; i < 32; i++) send(~(32'h1 << i));
        send(32'h0000_0000);

        // --- one value in each pc[31:28] region
        for (int r = 0; r < 16; r++) send(r << 28);

        // --- same pc applied repeatedly (output must stay stable)
        send(32'h0000_0100);
        send(32'h0000_0100);
        send(32'h0000_0100);
        send(32'hFFFF_FFFC);
        send(32'hFFFF_FFFC);
    endtask

endclass


// =============================================================================
// Random sequence
// =============================================================================
class pc_plus4_random_seq extends pc_plus4_base_seq;

    `uvm_object_utils(pc_plus4_random_seq)

    int unsigned num_items = 500;

    function new(string name = "pc_plus4_random_seq");
        super.new(name);
    endfunction

    task body();
        pc_plus4_seq_item item;

        repeat (num_items) begin
            item = pc_plus4_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize()) begin
                `uvm_error(get_type_name(), "randomize() failed")
            end
            finish_item(item);
        end
    endtask

endclass
