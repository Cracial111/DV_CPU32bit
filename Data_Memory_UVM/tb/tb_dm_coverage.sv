class dm_coverage extends uvm_subscriber #(dm_seq_item);

    `uvm_component_utils(dm_coverage)

    // region: 0 RAM, 1 ROM, 2 unmapped
    // eff: lần ghi hiệu lực (ce && we && RAM)
    // raw/waw: giao dịch này đọc / ghi đúng word vừa được ghi ở giao dịch trước
    covergroup cg with function sample(int region, bit we, bit ce, logic [3:0] mask,
                                       bit eff, int widx, logic [31:0] address,
                                       bit raw, bit waw);
        option.per_instance = 1;
        option.name         = "dm_cg";

        cp_region: coverpoint region { bins ram = {0}; bins rom = {1}; bins unmapped = {2}; }
        cp_we:     coverpoint we     { bins rd = {0};   bins wr = {1}; }
        cp_ce:     coverpoint ce     { bins off = {0};  bins on = {1}; }
        cx_region_op: cross cp_region, cp_we, cp_ce;           // 12 bin

        cp_mask: coverpoint mask iff (eff) { bins m[] = {[0:15]}; }

        cp_pos: coverpoint widx iff (region == 0) {
            bins first = {0};
            bins mid   = {[1:8190]};
            bins last  = {8191};
        }

        cp_boundary: coverpoint address {
            bins b[] = {32'h0000_0000, 32'h0000_FFFC, 32'h0001_0000, 32'h0FFF_FFFC,
                        32'h1000_0000, 32'h1000_7FFC, 32'h1001_0000};
            bins other = default;
        }

        cp_raw: coverpoint raw { bins hit = {1}; }
        cp_waw: coverpoint waw { bins hit = {1}; }
    endgroup

    logic [31:0] prev_widx;
    bit          prev_eff;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg = new();
    endfunction

    function void write(dm_seq_item t);
        dm_in_t i = t.in;
        int  region = dm_predictor::in_ram(i.address) ? 0 :
                      dm_predictor::in_rom(i.address) ? 1 : 2;
        bit  eff    = i.clk_enable && i.write_enable && (region == 0);
        int  widx   = (region == 0) ? int'(dm_predictor::word_idx(i.address)) : 0;
        bit  same   = prev_eff && (region == 0) && (widx == prev_widx);
        bit  raw    = same && !i.write_enable;
        bit  waw    = same && eff;

        cg.sample(region, i.write_enable, i.clk_enable, i.write_mask,
                  eff, widx, i.address, raw, waw);

        prev_eff  = eff;
        prev_widx = widx;
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("COVERAGE", $sformatf(
            "\n  cx_region_op=%0.1f%% cp_mask=%0.1f%% cp_pos=%0.1f%% cp_boundary=%0.1f%% cp_raw=%0.1f%% cp_waw=%0.1f%%\n  TOTAL covergroup = %0.2f%%",
            cg.cx_region_op.get_inst_coverage(), cg.cp_mask.get_inst_coverage(),
            cg.cp_pos.get_inst_coverage(), cg.cp_boundary.get_inst_coverage(),
            cg.cp_raw.get_inst_coverage(), cg.cp_waw.get_inst_coverage(),
            cg.get_inst_coverage()), UVM_NONE)
    endfunction

endclass