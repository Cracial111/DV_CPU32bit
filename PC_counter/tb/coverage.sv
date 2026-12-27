// relation between the pc held by the register and the next_pc being loaded
typedef enum {REL_SEQ, REL_HOLD, REL_FWD, REL_BWD, REL_WRAP} pc_rel_e;

class pc_counter_coverage extends uvm_subscriber #(pc_counter_seq_item);

    `uvm_component_utils(pc_counter_coverage)

    // -------------------------------------------------------------------------
    // Sampled at every clock edge.  pc = value held BEFORE the edge.
    // -------------------------------------------------------------------------
    covergroup cg_clk_edge with function sample (bit reset,
                                                 bit [31:0] next_pc,
                                                 bit [31:0] pc,
                                                 pc_rel_e   rel);
        option.per_instance = 1;
        option.name         = "cg_clk_edge";

        cp_reset : coverpoint reset {
            bins asserted   = {1'b1};
            bins deasserted = {1'b0};
        }

        cp_reset_trans : coverpoint reset {
            bins assert_edge   = (1'b0 => 1'b1);
            bins release_edge  = (1'b1 => 1'b0);
            bins held_2_cycles = (1'b1 => 1'b1);
            bins idle_2_cycles = (1'b0 => 1'b0);
        }

        cp_align : coverpoint next_pc[1:0] {
            bins aligned       = {2'b00};
            bins misaligned_01 = {2'b01};
            bins misaligned_10 = {2'b10};
            bins misaligned_11 = {2'b11};
        }

        cp_region : coverpoint next_pc[31:28] {
            bins region[4] = {[4'h0:4'hF]};
        }

        cp_next_special : coverpoint next_pc {
            bins zero           = {32'h0000_0000};
            bins four           = {32'h0000_0004};
            bins word_max       = {32'hFFFF_FFFC};
            bins all_ones       = {32'hFFFF_FFFF};
            bins upper_boundary = {32'h7FFF_FFFF};
            bins sign_boundary  = {32'h8000_0000};
        }

        cp_pc_special : coverpoint pc {
            bins zero          = {32'h0000_0000};
            bins word_max      = {32'hFFFF_FFFC};
            bins all_ones      = {32'hFFFF_FFFF};
            bins sign_boundary = {32'h8000_0000};
        }

        cp_pc_zero : coverpoint (pc == 32'h0) {
            bins zero    = {1'b1};
            bins nonzero = {1'b0};
        }

        cp_rel : coverpoint rel iff (!reset) {
            bins sequential = {REL_SEQ};    // next_pc == pc + 4
            bins hold       = {REL_HOLD};   // next_pc == pc
            bins jump_fwd   = {REL_FWD};
            bins jump_bwd   = {REL_BWD};
            bins wrap       = {REL_WRAP};   // 0xFFFFFFFC -> 0
        }

        cross_reset_align  : cross cp_reset, cp_align;     // next_pc ignored while reset
        // With an ASYNC reset, pc is already 0 whenever reset is high at a clock edge,
        // so <asserted, nonzero> can never happen -> ignored (the real "reset while
        // pc != 0" case is covered in cg_async_reset / cross_phase_pc).
        cross_reset_pczero : cross cp_reset, cp_pc_zero {
            ignore_bins async_reset_already_cleared =
                binsof(cp_reset.asserted) && binsof(cp_pc_zero.nonzero);
        }
    endgroup

    // -------------------------------------------------------------------------
    // Sampled every time reset rises (async reset event)
    // -------------------------------------------------------------------------
    covergroup cg_async_reset with function sample (bit clk_level,
                                                    bit [31:0] pc_before,
                                                    bit [31:0] pc_after);
        option.per_instance = 1;
        option.name         = "cg_async_reset";

        cp_phase : coverpoint clk_level {
            bins clk_high = {1'b1};
            bins clk_low  = {1'b0};
        }

        cp_pc_before : coverpoint (pc_before == 32'h0) {
            bins zero    = {1'b1};
            bins nonzero = {1'b0};
        }

        cp_pc_after : coverpoint pc_after {
            bins cleared = {32'h0};
        }

        cross_phase_pc : cross cp_phase, cp_pc_before;
    endgroup

    // -------------------------------------------------------------------------
    function new(string name = "pc_counter_coverage", uvm_component parent = null);
        super.new(name, parent);
        cg_clk_edge    = new();
        cg_async_reset = new();
    endfunction

    function pc_rel_e calc_rel(bit [31:0] npc, bit [31:0] cur);
        if      (cur == 32'hFFFF_FFFC && npc == 32'h0) return REL_WRAP;
        else if (npc == cur + 32'd4)                   return REL_SEQ;
        else if (npc == cur)                           return REL_HOLD;
        else if (npc >  cur)                           return REL_FWD;
        else                                           return REL_BWD;
    endfunction

    function void write(pc_counter_seq_item t);
        case (t.kind)
            PC_CLK_EDGE: begin
                // first edge after power-up: pc is still X, nothing meaningful to sample
                if (!$isunknown(t.pc))
                    cg_clk_edge.sample(t.reset, t.next_pc, t.pc, calc_rel(t.next_pc, t.pc));
            end
            PC_ASYNC_RESET: begin
                if (!$isunknown(t.pc_before) && !$isunknown(t.pc))
                    cg_async_reset.sample(t.clk_level, t.pc_before, t.pc);
            end
        endcase
    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("COV",
            $sformatf("Functional coverage | cg_clk_edge=%0.2f%% | cg_async_reset=%0.2f%%",
                      cg_clk_edge.get_inst_coverage(),
                      cg_async_reset.get_inst_coverage()), UVM_NONE)
    endfunction

endclass
