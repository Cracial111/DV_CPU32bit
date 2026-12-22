// which source the DUT must select (priority: stall > trap > jump > miss > estimation > pc+4)
typedef enum {SEL_HOLD, SEL_TRAP, SEL_JUMP, SEL_MISS, SEL_EST, SEL_SEQ} pc_controller_sel_e;

class pc_controller_seq_item extends uvm_sequence_item;

    // ---------------- stimulus ----------------
    rand bit        pc_stall;
    rand bit        trapped;
    rand bit        jump;
    rand bit        branch_prediction_miss;
    rand bit        branch_estimation;
    rand bit [31:0] pc;
    rand bit [31:0] jump_target;
    rand bit [31:0] branch_target;
    rand bit [31:0] branch_target_actual;
    rand bit [31:0] trap_target;

    // ---------------- observation (filled by the monitor) ----------------
    logic [31:0]    next_pc;          // logic: keeps X/Z visible to the scoreboard

    `uvm_object_utils(pc_controller_seq_item)

    // every control combination must appear often: all 32 combinations are legal at block level
    constraint c_ctrl_dist {
        pc_stall               dist {1'b0 := 80, 1'b1 := 20};
        trapped                dist {1'b0 := 75, 1'b1 := 25};
        jump                   dist {1'b0 := 60, 1'b1 := 40};
        branch_prediction_miss dist {1'b0 := 60, 1'b1 := 40};
        branch_estimation      dist {1'b0 := 50, 1'b1 := 50};
    }

    constraint c_pc_dist {
        pc dist {
            [32'h0000_0000 : 32'hFFFF_FFFF] :/ 85,
            [32'hFFFF_FFF0 : 32'hFFFF_FFFF] :/ 10,   // wrap-around of pc + 4
            [32'h7FFF_FFF0 : 32'h7FFF_FFFF] :/ 5     // sign boundary
        };
    }

    // all candidate outputs are different -> a wrong mux selection can never be hidden
    constraint c_distinct {
        jump_target          != pc;
        branch_target        != pc;
        branch_target_actual != pc;
        trap_target          != pc;

        jump_target          != pc + 32'd4;
        branch_target        != pc + 32'd4;
        branch_target_actual != pc + 32'd4;
        trap_target          != pc + 32'd4;

        jump_target          != branch_target;
        jump_target          != branch_target_actual;
        jump_target          != trap_target;
        branch_target        != branch_target_actual;
        branch_target        != trap_target;
        branch_target_actual != trap_target;
    }

    function new(string name = "pc_controller_seq_item");
        super.new(name);
    endfunction

    function string convert2string();
        return $sformatf("stall=%0b trap=%0b jump=%0b miss=%0b est=%0b pc=%08h -> next_pc=%08h",
                         pc_stall, trapped, jump, branch_prediction_miss, branch_estimation,
                         pc, next_pc);
    endfunction

endclass
