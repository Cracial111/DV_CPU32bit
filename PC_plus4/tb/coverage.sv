class pc_plus4_coverage extends uvm_subscriber #(pc_plus4_seq_item);

    `uvm_component_utils(pc_plus4_coverage)

    bit [31:0] prev_pc;
    bit        have_prev;

    covergroup cg_pc_plus4 with function sample (bit [31:0]   pc,
                                                 bit [31:0]   res,
                                                 int unsigned carry_len,
                                                 bit          repeated);
        option.per_instance = 1;
        option.name         = "cg_pc_plus4";

        cp_pc_lsb : coverpoint pc[1:0] {
            bins low_00 = {2'b00};
            bins low_01 = {2'b01};
            bins low_10 = {2'b10};
            bins low_11 = {2'b11};
        }

        cp_region : coverpoint pc[31:28] {
            bins region[16] = {[4'h0:4'hF]};
        }

        // carry out of bit 31 (pc + 4 wraps) when pc is 0xFFFFFFFC..0xFFFFFFFF
        cp_wrap : coverpoint (pc >= 32'hFFFF_FFFC) {
            bins no_wrap = {1'b0};
            bins wrap    = {1'b1};
        }

        // number of consecutive 1s in pc starting at bit 2 = length of the carry chain
        cp_carry_len : coverpoint carry_len {
            bins len_0       = {0};
            bins len_1       = {1};
            bins len_2_to_7  = {[2:7]};
            bins len_8_to_15 = {[8:15]};
            bins len_16_to_29 = {[16:29]};
            bins len_30_full = {30};             // pc[31:2] all ones -> wrap
        }

        cp_pc_msb  : coverpoint pc[31]  { bins zero = {1'b0}; bins one = {1'b1}; }
        cp_res_msb : coverpoint res[31] { bins zero = {1'b0}; bins one = {1'b1}; }

        cp_special_pc : coverpoint pc {
            bins zero            = {32'h0000_0000};
            bins sign_transition = {32'h7FFF_FFFC};
            bins sign_boundary   = {32'h8000_0000};
            bins wrap_start      = {32'hFFFF_FFFC};
            bins maximum         = {32'hFFFF_FFFF};
        }

        cp_repeat : coverpoint repeated {
            bins new_value = {1'b0};
            bins repeated  = {1'b1};            // same pc applied twice in a row
        }

        cross_lsb_wrap : cross cp_pc_lsb, cp_wrap;
        cross_msb      : cross cp_pc_msb, cp_res_msb;   // incl. 0->1 (sign cross) and 1->0 (wrap)
    endgroup

    function new(string name = "pc_plus4_coverage", uvm_component parent = null);
        super.new(name, parent);
        cg_pc_plus4 = new();
        have_prev   = 1'b0;
        prev_pc     = 32'h0;
    endfunction

    function int unsigned calc_carry_len(bit [31:0] p);
        int unsigned n;
        n = 0;
        for (int i = 2; i < 32; i++) begin
            if (p[i]) n++;
            else      break;
        end
        return n;
    endfunction

    function void write(pc_plus4_seq_item t);
        bit repeated;

        // X/Z output is reported by the scoreboard; do not count it as coverage
        if ($isunknown(t.pc) || $isunknown(t.pc_plus_4)) return;

        repeated = have_prev && (t.pc == prev_pc);
        cg_pc_plus4.sample(t.pc, t.pc_plus_4, calc_carry_len(t.pc), repeated);

        prev_pc   = t.pc;
        have_prev = 1'b1;
    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("COV", $sformatf("Functional coverage | cg_pc_plus4=%0.2f%%",
                                   cg_pc_plus4.get_inst_coverage()), UVM_NONE)
    endfunction

endclass
