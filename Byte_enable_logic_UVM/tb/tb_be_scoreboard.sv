class be_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(be_scoreboard)

    uvm_analysis_imp #(be_seq_item, be_scoreboard) imp;
    be_predictor predictor;
    int pass_count, fail_count;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        imp       = new("imp", this);
        predictor = new();
    endfunction

    function void write(be_seq_item t);
        be_exp_t exp = predictor.predict(t.in);

        // mask: luôn kiểm tra (an toàn cho memory). Data: chỉ khi có ý nghĩa.
        bit mask_ok = (t.out.mask === exp.out.mask);
        bit rf_ok   = !exp.chk_rf_wd || (t.out.rf_wd === exp.out.rf_wd);
        bit dm_ok   = !exp.chk_dm_wd || (t.out.dm_wd === exp.out.dm_wd);

        if (mask_ok && rf_ok && dm_ok) begin
            pass_count++;
        end
        else begin
            fail_count++;
            `uvm_error("BE_MISMATCH", $sformatf(
                "%s\n  actual  : rf_wd=%08h dm_wd=%08h mask=%04b\n  expected: rf_wd=%08h%s dm_wd=%08h%s mask=%04b  [mask_ok=%0b rf_ok=%0b dm_ok=%0b]",
                t.convert2string(),
                t.out.rf_wd, t.out.dm_wd, t.out.mask,
                exp.out.rf_wd, exp.chk_rf_wd ? "" : "(dc)",
                exp.out.dm_wd, exp.chk_dm_wd ? "" : "(dc)",
                exp.out.mask, mask_ok, rf_ok, dm_ok))
        end
    endfunction

    function void check_phase(uvm_phase phase);
        super.check_phase(phase);
        if (pass_count + fail_count == 0)
            `uvm_error("ZERO_TXN", "Scoreboard received no transaction")
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("SUMMARY", $sformatf("PASS=%0d FAIL=%0d", pass_count, fail_count), UVM_NONE)
    endfunction

endclass
