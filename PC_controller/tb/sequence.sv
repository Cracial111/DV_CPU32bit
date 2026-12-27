// =============================================================================
// Base sequence : helper tasks. One item = one set of input values.
// =============================================================================
class pc_controller_base_seq extends uvm_sequence #(pc_controller_seq_item);

    `uvm_object_utils(pc_controller_base_seq)

    // fixed targets, different from each other and from pc / pc+4 of the pc values used below
    localparam bit [31:0] JT  = 32'hAAAA_0010;
    localparam bit [31:0] BT  = 32'hBBBB_0020;
    localparam bit [31:0] BTA = 32'hCCCC_0030;
    localparam bit [31:0] TT  = 32'hDDDD_0040;

    function new(string name = "pc_controller_base_seq");
        super.new(name);
    endfunction

    // everything explicit
    task send_full(bit stall, bit trap, bit jmp, bit miss, bit est,
                   bit [31:0] pc_v, bit [31:0] jt, bit [31:0] bt,
                   bit [31:0] bta,  bit [31:0] tt);
        pc_controller_seq_item item;
        item = pc_controller_seq_item::type_id::create("item");
        start_item(item);
        item.pc_stall               = stall;
        item.trapped                = trap;
        item.jump                   = jmp;
        item.branch_prediction_miss = miss;
        item.branch_estimation      = est;
        item.pc                     = pc_v;
        item.jump_target            = jt;
        item.branch_target          = bt;
        item.branch_target_actual   = bta;
        item.trap_target            = tt;
        finish_item(item);
    endtask

    // control bits + pc, with the fixed targets
    task send(bit stall, bit trap, bit jmp, bit miss, bit est, bit [31:0] pc_v);
        send_full(stall, trap, jmp, miss, est, pc_v, JT, BT, BTA, TT);
    endtask

endclass


// =============================================================================
// Directed 1 : ALL 32 control combinations x 5 pc values
// =============================================================================
class pc_controller_ctrl_seq extends pc_controller_base_seq;

    `uvm_object_utils(pc_controller_ctrl_seq)

    function new(string name = "pc_controller_ctrl_seq");
        super.new(name);
    endfunction

    task body();
        bit [31:0] pcs [5];

        pcs[0] = 32'h0000_1000;     // normal
        pcs[1] = 32'hFFFF_FFFC;     // pc + 4 wraps to 0
        pcs[2] = 32'h7FFF_FFFC;     // pc + 4 crosses the sign boundary
        pcs[3] = 32'h0000_0000;
        pcs[4] = 32'hFFFF_FFFF;

        foreach (pcs[p]) begin
            for (int c = 0; c < 32; c++) begin
                // c = {stall, trap, jump, miss, est}
                send(c[4], c[3], c[2], c[1], c[0], pcs[p]);
            end
        end
    endtask

endclass


// =============================================================================
// Directed 2 : walking ones / zeros on every data input, each of the 6 selections
// =============================================================================
class pc_controller_walk_seq extends pc_controller_base_seq;

    `uvm_object_utils(pc_controller_walk_seq)

    function new(string name = "pc_controller_walk_seq");
        super.new(name);
    endfunction

    task body();
        bit [31:0] one;

        for (int i = 0; i < 32; i++) begin
            one = 32'h1 << i;
            // s: 0 hold, 1 trap, 2 jump, 3 miss, 4 estimation, 5 sequential (pc + 4)
            for (int s = 0; s < 6; s++) begin
                send_full(s == 0, s == 1, s == 2, s == 3, s == 4,
                          one,
                          ~(32'h1 << ((i + 1) % 32)),     // jump_target
                           (32'h1 << ((i + 2) % 32)),     // branch_target
                          ~(32'h1 << ((i + 3) % 32)),     // branch_target_actual
                           (32'h1 << ((i + 4) % 32)));    // trap_target
            end
        end
    endtask

endclass


// =============================================================================
// Random sequence
// =============================================================================
class pc_controller_random_seq extends pc_controller_base_seq;

    `uvm_object_utils(pc_controller_random_seq)

    int unsigned num_items = 1000;

    function new(string name = "pc_controller_random_seq");
        super.new(name);
    endfunction

    task body();
        pc_controller_seq_item item;

        repeat (num_items) begin
            item = pc_controller_seq_item::type_id::create("item");
            start_item(item);
            if (!item.randomize()) begin
                `uvm_error(get_type_name(), "randomize() failed")
            end
            finish_item(item);
        end
    endtask

endclass
