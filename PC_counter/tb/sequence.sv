// =============================================================================
// Base sequence : helper tasks. One item = one clock cycle.
// =============================================================================
class pc_counter_base_seq extends uvm_sequence #(pc_counter_seq_item);

    `uvm_object_utils(pc_counter_base_seq)

    function new(string name = "pc_counter_base_seq");
        super.new(name);
    endfunction

    // one cycle with a given reset LEVEL and next_pc
    task send(bit rst, bit [31:0] npc);
        pc_counter_seq_item item;
        item = pc_counter_seq_item::type_id::create("item");
        start_item(item);
        item.reset        = rst;
        item.next_pc      = npc;
        item.glitch       = 1'b0;
        item.glitch_delay = 1;
        item.glitch_width = 2;
        finish_item(item);
    endtask

    // one cycle where reset is only a short PULSE (async reset test)
    //   delay_ns : 1..3 -> clk high phase, 5..6 -> clk low phase ; delay+width <= 8
    task send_glitch(bit [31:0] npc, int unsigned delay_ns, int unsigned width_ns);
        pc_counter_seq_item item;
        item = pc_counter_seq_item::type_id::create("item_glitch");
        start_item(item);
        item.reset        = 1'b0;
        item.next_pc      = npc;
        item.glitch       = 1'b1;
        item.glitch_delay = delay_ns;
        item.glitch_width = width_ns;
        finish_item(item);
    endtask

endclass


// =============================================================================
// Reset sequence : power-up reset, reset in every situation, async pulses
// =============================================================================
class pc_counter_reset_seq extends pc_counter_base_seq;

    `uvm_object_utils(pc_counter_reset_seq)

    function new(string name = "pc_counter_reset_seq");
        super.new(name);
    endfunction

    task body();
        // --- power-up reset: held 2 cycles, then released
        send(1'b1, 32'h0000_0000);
        send(1'b1, 32'h0000_0000);
        send(1'b0, 32'h0000_0000);

        // --- reset while pc != 0, with every next_pc alignment (next_pc must be ignored)
        send(1'b0, 32'h0000_0100);
        send(1'b1, 32'h0000_0001);
        send(1'b0, 32'h0000_0200);
        send(1'b1, 32'h0000_0002);
        send(1'b0, 32'h0000_0300);
        send(1'b1, 32'h0000_0003);
        send(1'b0, 32'h0000_0400);
        send(1'b1, 32'h0000_0000);

        // --- reset again while pc is already 0, then release with a new value
        send(1'b1, 32'hDEAD_BEEF);
        send(1'b0, 32'h0000_0010);

        // --- async reset PULSE, pc != 0 : clk high phase, then clk low phase
        send(1'b0, 32'h0000_0100);
        send_glitch(32'h0000_0104, 1, 2);
        send(1'b0, 32'h0000_0108);
        send_glitch(32'h0000_010C, 3, 3);
        send(1'b0, 32'h0000_0110);
        send_glitch(32'h0000_0114, 5, 3);
        send(1'b0, 32'h0000_0118);
        send_glitch(32'h0000_011C, 6, 2);

        // --- async reset PULSE while pc is already 0
        send(1'b0, 32'h0000_0000);
        send_glitch(32'h0000_0020, 1, 2);
        send(1'b0, 32'h0000_0000);
        send_glitch(32'h0000_0024, 6, 2);

        // --- back to normal operation
        send(1'b0, 32'h0000_0028);
        send(1'b0, 32'h0000_002C);
    endtask

endclass


// =============================================================================
// Directed sequence : toggle every bit, corner values, pc+4 flow, hold, jumps
// =============================================================================
class pc_counter_directed_seq extends pc_counter_base_seq;

    `uvm_object_utils(pc_counter_directed_seq)

    function new(string name = "pc_counter_directed_seq");
        super.new(name);
    endfunction

    task body();
        // --- walking ones / walking zeros : every pc/next_pc bit toggles 0->1 and 1->0
        send(1'b0, 32'h0);
        for (int i = 0; i < 32; i++) send(1'b0,   32'h1 << i);
        for (int i = 0; i < 32; i++) send(1'b0, ~(32'h1 << i));
        send(1'b0, 32'h0);

        // --- sequential instruction flow (pc + 4)
        for (int i = 1; i <= 16; i++) send(1'b0, i * 4);

        // --- hold same value (next_pc == pc)
        send(1'b0, 32'h0000_0100);
        send(1'b0, 32'h0000_0100);
        send(1'b0, 32'h0000_0100);

        // --- forward jump, backward jump
        send(1'b0, 32'h0000_1000);
        send(1'b0, 32'h0000_0100);

        // --- sign boundary
        send(1'b0, 32'h7FFF_FFFF);
        send(1'b0, 32'h8000_0000);

        // --- wrap-around of pc + 4
        send(1'b0, 32'hFFFF_FFF8);
        send(1'b0, 32'hFFFF_FFFC);
        send(1'b0, 32'h0000_0000);

        // --- all ones
        send(1'b0, 32'hFFFF_FFFF);
        send(1'b0, 32'h0000_0000);
        send(1'b0, 32'h0000_0004);
    endtask

endclass


// =============================================================================
// Random sequence : constrained random (reset 10 %, glitch 5 %, ~30 % pc+4)
// =============================================================================
class pc_counter_random_seq extends pc_counter_base_seq;

    `uvm_object_utils(pc_counter_random_seq)

    int unsigned num_items = 500;

    function new(string name = "pc_counter_random_seq");
        super.new(name);
    endfunction

    task body();
        pc_counter_seq_item item;
        bit [31:0]          model_pc;

        model_pc = 32'h0;

        repeat (num_items) begin
            item = pc_counter_seq_item::type_id::create("item");
            start_item(item);

            if (!item.randomize()) begin
                `uvm_error(get_type_name(), "randomize() failed")
            end

            // ~30 % : normal instruction flow
            if (!item.reset && !item.glitch && ($urandom_range(99, 0) < 30))
                item.next_pc = model_pc + 32'd4;

            finish_item(item);

            model_pc = item.reset ? 32'h0 : item.next_pc;
        end
    endtask

endclass
