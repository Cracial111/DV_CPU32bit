// Two read ports are checked against the GOLDEN model (golden.sv, independent of the RTL).
//
//  STRICT  (uvm_error on mismatch) - behaviour that is clearly intended:
//     - pc, word-aligned, word index 0..2047          -> golden word
//     - rom_address[31:16] == 0, aligned, index 0..2047 -> golden word
//     - rom_address[31:16] != 0                         -> 32'h0   (explicit else-branch in the RTL)
//
//  UNSPECIFIED (spec / vplan do not define it; uvm_warning if the RTL differs from the
//  "natural" behaviour, behaviour is only RECORDED, never an error):
//     - address[1:0] != 0 in range                      -> word containing the address
//     - pc word index >= 2048 / rom word index 2048..16383 -> X (read outside the array)
class im_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(im_scoreboard)

    uvm_analysis_imp #(im_seq_item, im_scoreboard) analysis_export;

    im_predictor predictor;

    int strict_pass;
    int strict_fail;
    int unspec_match;
    int unspec_diff;
    int cat_count [string];      // how many times each category was exercised

    function new(string name = "im_scoreboard", uvm_component parent = null);
        super.new(name, parent);
        analysis_export = new("analysis_export", this);
        strict_pass  = 0;
        strict_fail  = 0;
        unspec_match = 0;
        unspec_diff  = 0;
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        predictor = im_predictor::type_id::create("predictor");
    endfunction

    function void write(im_seq_item t);
        check_pc(t);
        check_rom(t);
    endfunction

    // ---------------------------------------------------------------- pc port
    function void check_pc(im_seq_item t);
        logic [31:0] exp_word;
        im_chk_e     kind;
        string       cat;
        predictor.predict_pc(t.pc, exp_word, kind, cat);
        dispatch(kind, cat, t.pc, t.instruction, exp_word);
    endfunction

    // ---------------------------------------------------------------- rom port
    function void check_rom(im_seq_item t);
        logic [31:0] exp_word;
        im_chk_e     kind;
        string       cat;
        predictor.predict_rom(t.rom_address, exp_word, kind, cat);
        dispatch(kind, cat, t.rom_address, t.rom_read_data, exp_word);
    endfunction

    function void dispatch(im_chk_e kind, string cat, bit [31:0] addr,
                           logic [31:0] actual, logic [31:0] exp_word);
        case (kind)
            IM_CHK_STRICT:   strict_cmp(cat, addr, actual, exp_word);
            IM_CHK_UNSPEC:   unspec_cmp(cat, addr, actual, exp_word);
            IM_CHK_UNSPEC_X: unspec_x  (cat, addr, actual);
        endcase
    endfunction

    // ---------------------------------------------------------------- compare helpers
    function void count_cat(string cat);
        if (cat_count.exists(cat)) cat_count[cat]++;
        else                       cat_count[cat] = 1;
    endfunction

    function void strict_cmp(string cat, bit [31:0] addr, logic [31:0] actual, bit [31:0] expected);
        count_cat(cat);
        if (actual === expected) begin
            strict_pass++;
            `uvm_info("SCB", $sformatf("PASS | %s | addr=%08h data=%08h", cat, addr, actual), UVM_HIGH)
        end
        else begin
            strict_fail++;
            `uvm_error("SCB", $sformatf("FAIL | %s | addr=%08h expected=%08h actual=%08h",
                                        cat, addr, expected, actual))
        end
    endfunction

    function void unspec_cmp(string cat, bit [31:0] addr, logic [31:0] actual, bit [31:0] expected);
        count_cat(cat);
        if (actual === expected) unspec_match++;
        else begin
            unspec_diff++;
            `uvm_warning("SCB_UNSPEC", $sformatf("%s | addr=%08h expected(natural)=%08h actual=%08h  (behaviour not specified)",
                                                 cat, addr, expected, actual))
        end
    endfunction

    function void unspec_x(string cat, bit [31:0] addr, logic [31:0] actual);
        count_cat(cat);
        if (actual === 32'hxxxx_xxxx) unspec_match++;
        else begin
            unspec_diff++;
            `uvm_warning("SCB_UNSPEC", $sformatf("%s | addr=%08h actual=%08h (RTL normally returns X here; behaviour not specified)",
                                                 cat, addr, actual))
        end
    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);

        `uvm_info("SCB", $sformatf("STRICT checks: PASS=%0d FAIL=%0d | UNSPECIFIED observations: same-as-expected=%0d differs=%0d",
                                   strict_pass, strict_fail, unspec_match, unspec_diff), UVM_NONE)
        foreach (cat_count[c]) begin
            `uvm_info("SCB", $sformatf("  category %-15s : %0d reads", c, cat_count[c]), UVM_NONE)
        end

        if (strict_fail == 0 && strict_pass > 0) begin
            `uvm_info("SCB", "*** TEST PASSED ***", UVM_NONE)
        end
        else begin
            `uvm_error("SCB", "*** TEST FAILED (mismatch or no check executed) ***")
        end
    endfunction

endclass
