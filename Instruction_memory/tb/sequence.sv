// =============================================================================
// Base sequence
// =============================================================================
class im_base_seq extends uvm_sequence #(im_seq_item);

    `uvm_object_utils(im_base_seq)

    function new(string name = "im_base_seq");
        super.new(name);
    endfunction

    // one item: both read ports are driven in the same step
    task send(bit [31:0] pc_v, bit [31:0] rom_v);
        im_seq_item item;
        item = im_seq_item::type_id::create("item");
        start_item(item);
        item.pc          = pc_v;
        item.rom_address = rom_v;
        finish_item(item);
    endtask

endclass


// =============================================================================
// Sweep : read EVERY word of the ROM on both ports (pc ascending, rom_address descending)
// =============================================================================
class im_sweep_seq extends im_base_seq;

    `uvm_object_utils(im_sweep_seq)

    function new(string name = "im_sweep_seq");
        super.new(name);
    endfunction

    task body();
        for (int k = 0; k < 2048; k++) send(k * 4, (2047 - k) * 4);
    endtask

endclass


// =============================================================================
// Directed : key words, bit-level look-alike pairs, boundaries, unaligned, out of range
// =============================================================================
class im_directed_seq extends im_base_seq;

    `uvm_object_utils(im_directed_seq)

    function new(string name = "im_directed_seq");
        super.new(name);
    endfunction

    task body();
        int unsigned key_words[];
        int unsigned pc_reps[];
        int unsigned rom_reps[];
        bit [31:0]   far_pc[];
        bit [31:0]   noacc[];

        // --- words with special meaning (both ports read the same word)
        //  0 first | 5/6 SRLI/SRAI | 9/10 ADD/SUB | 15/16 SRL/SRA | 22 LUI | 24..28 loads
        //  32 JAL | 33..38 branches | 39 JALR | 40..45 CSR | 47 ECALL | 55 EBREAK | 54,99 JAL
        //  1024..1042 trap handler (1038 = MRET) | 2047 last word | 2046, 1043, 100, 1023 neighbours
        key_words = '{0, 1, 2, 4, 5, 6, 9, 10, 15, 16, 22, 24, 25, 26, 27, 28, 30, 31, 32, 33, 34, 35,
                      36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 54, 55, 57, 62, 63, 98,
                      99, 100, 1023, 1024, 1029, 1034, 1036, 1037, 1038, 1039, 1042, 1043, 2046, 2047};
        foreach (key_words[i]) send(key_words[i] * 4, key_words[i] * 4);

        // --- look-alike pairs back to back (differ in 1 bit): ADD/SUB, SRL/SRA, SRLI/SRAI, ECALL/EBREAK
        send(9 * 4,  10 * 4);   send(10 * 4, 9 * 4);
        send(15 * 4, 16 * 4);   send(16 * 4, 15 * 4);
        send(5 * 4,  6 * 4);    send(6 * 4,  5 * 4);
        send(47 * 4, 55 * 4);   send(55 * 4, 47 * 4);

        // --- every pc region x every address[1:0]   (unaligned reads)
        pc_reps = '{0, 50, 500, 1030, 1500, 2047, 2048, 40000, 70000};
        foreach (pc_reps[i]) begin
            for (int l = 0; l < 4; l++) send(pc_reps[i] * 4 + l, 32'h0);
        end

        // --- every rom_address region x address[1:0]
        rom_reps = '{0, 50, 500, 1030, 1500, 2047, 3000};
        foreach (rom_reps[i]) begin
            for (int l = 0; l < 4; l++) send(32'h0, rom_reps[i] * 4 + l);
        end

        // --- pc far out of range, alias candidates (upper bits != 0, low bits point to a valid word)
        far_pc = '{32'h0000_2000, 32'h0000_2004, 32'h0000_FFFC, 32'h0001_0000, 32'h0001_0004,
                   32'h0002_0000, 32'h8000_0000, 32'hFFFF_FFFC, 32'hFFFF_FFFF};
        foreach (far_pc[i]) send(far_pc[i], 32'h0);

        // --- rom port: address[31:16] != 0 (not accessible), also with the upper-bits corner values
        noacc = '{32'h0001_0000, 32'h0001_0004, 32'h0002_0004, 32'h8000_0000, 32'h8000_0004,
                  32'hFFFE_0000, 32'hFFFF_0000, 32'hFFFF_FFFC, 32'hFFFF_FFFF};
        foreach (noacc[i]) send(32'h0, noacc[i]);

        // --- rom port gap (inside [15:0] but beyond the 2048 words)
        send(32'h0, 32'h0000_2000);
        send(32'h0, 32'h0000_FFFC);

        // --- both ports on the same word / on different words
        send(32'h0000_0010, 32'h0000_0010);
        send(32'h0000_0010, 32'h0000_0014);
    endtask

endclass


// =============================================================================
// Program-flow order : sequential fetch, jumps, trap handler, polling loop
// =============================================================================
class im_flow_seq extends im_base_seq;

    `uvm_object_utils(im_flow_seq)

    function new(string name = "im_flow_seq");
        super.new(name);
    endfunction

    task body();
        // main program
        for (int i = 0; i <= 47; i++) send(i * 4, (i + 1) * 4);
        // ECALL -> trap handler (word 1024 = 0x1000) ... MRET
        for (int i = 1024; i <= 1038; i++) send(i * 4, (i + 1) * 4);
        // return and continue
        for (int i = 48; i <= 58; i++) send(i * 4, (i + 1) * 4);
        // UART polling loop: LW / ANDI / BNE back to LW, repeated, then SB and next character
        for (int rep = 0; rep < 3; rep++) begin
            for (int i = 60; i <= 62; i++) send(i * 4, 0);
        end
        for (int i = 63; i <= 99; i++) send(i * 4, 0);
        send(55 * 4, 0);        // JAL back to EBREAK
    endtask

endclass


// =============================================================================
// Repeat / alternate : same address many times, rapid address changes
// =============================================================================
class im_repeat_seq extends im_base_seq;

    `uvm_object_utils(im_repeat_seq)

    function new(string name = "im_repeat_seq");
        super.new(name);
    endfunction

    task body();
        // rapid change every step
        send(32'h0000_0000, 32'h0000_0000);
        send(32'h0000_00A0, 32'h0000_0028);
        send(32'h0000_0060, 32'h0000_0018);
        send(32'h0000_0130, 32'h0000_004C);
        send(32'h0000_0000, 32'h0000_0000);
        // same address repeated, interleaved with others
        repeat (3) send(32'h0000_0024, 32'h0000_0024);
        send(32'h0000_0040, 32'h0000_0040);
        send(32'h0000_0024, 32'h0000_0024);
        send(32'h0000_1000, 32'h0000_1000);
        send(32'h0000_0024, 32'h0000_0024);
        send(32'h0000_2000, 32'h0000_2000);      // out of range in the middle of valid reads
        send(32'h0000_0024, 32'h0000_0024);
    endtask

endclass


// =============================================================================
// Random sequence
// =============================================================================
class im_random_seq extends im_base_seq;

    `uvm_object_utils(im_random_seq)

    int unsigned num_items = 2000;

    function new(string name = "im_random_seq");
        super.new(name);
    endfunction

    task body();
        im_seq_item item;

        repeat (num_items) begin
            item = im_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize()) begin
                `uvm_error(get_type_name(), "randomize() failed")
            end
            finish_item(item);
        end
    endtask

endclass
