class pc_controller_coverage extends uvm_subscriber #(pc_controller_seq_item);

    `uvm_component_utils(pc_controller_coverage)

    covergroup cg_pc_controller with function sample (bit stall,
                                                      bit trap,
                                                      bit jmp,
                                                      bit miss,
                                                      bit est,
                                                      bit [31:0] pc,
                                                      pc_controller_sel_e sel);
        option.per_instance = 1;
        option.name         = "cg_pc_controller";

        cp_stall : coverpoint stall { bins low = {1'b0}; bins high = {1'b1}; }
        cp_trap  : coverpoint trap  { bins low = {1'b0}; bins high = {1'b1}; }
        cp_jump  : coverpoint jmp   { bins low = {1'b0}; bins high = {1'b1}; }
        cp_miss  : coverpoint miss  { bins low = {1'b0}; bins high = {1'b1}; }
        cp_est   : coverpoint est   { bins low = {1'b0}; bins high = {1'b1}; }

        // which source the priority chain selects
        cp_sel : coverpoint sel {
            bins sel_hold = {SEL_HOLD};     // pc_stall
            bins sel_trap = {SEL_TRAP};     // trap_target
            bins sel_jump = {SEL_JUMP};     // jump_target
            bins sel_miss = {SEL_MISS};     // branch_target_actual
            bins sel_est  = {SEL_EST};      // branch_target
            bins sel_seq  = {SEL_SEQ};      // pc + 4
        }

        // all 2^5 = 32 combinations of the control inputs (every priority conflict)
        cross_ctrl : cross cp_stall, cp_trap, cp_jump, cp_miss, cp_est;

        // pc + 4 wraps modulo 2^32 for pc = 0xFFFFFFFC..0xFFFFFFFF
        cp_wrap : coverpoint (pc >= 32'hFFFF_FFFC) {
            bins no_wrap = {1'b0};
            bins wrap    = {1'b1};
        }

        cp_pc_special : coverpoint pc {
            bins zero            = {32'h0000_0000};
            bins sign_transition = {32'h7FFF_FFFC};
            bins wrap_start      = {32'hFFFF_FFFC};
            bins maximum         = {32'hFFFF_FFFF};
        }

        cross_sel_wrap : cross cp_sel, cp_wrap;
    endgroup

    function new(string name = "pc_controller_coverage", uvm_component parent = null);
        super.new(name, parent);
        cg_pc_controller = new();
    endfunction

    function pc_controller_sel_e calc_sel(pc_controller_seq_item t);
        if      (t.pc_stall)               return SEL_HOLD;
        else if (t.trapped)                return SEL_TRAP;
        else if (t.jump)                   return SEL_JUMP;
        else if (t.branch_prediction_miss) return SEL_MISS;
        else if (t.branch_estimation)      return SEL_EST;
        else                               return SEL_SEQ;
    endfunction

    function void write(pc_controller_seq_item t);
        // X/Z output is reported by the scoreboard; do not count it as coverage
        if ($isunknown(t.next_pc)) return;

        cg_pc_controller.sample(t.pc_stall, t.trapped, t.jump,
                                t.branch_prediction_miss, t.branch_estimation,
                                t.pc, calc_sel(t));
    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("COV", $sformatf("Functional coverage | cg_pc_controller=%0.2f%%",
                                   cg_pc_controller.get_inst_coverage()), UVM_NONE)
    endfunction

endclass
