class dm_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(dm_scoreboard)

    uvm_analysis_imp #(dm_seq_item, dm_scoreboard) imp;
    dm_predictor predictor;
    int pass_count, fail_count;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        imp       = new("imp", this);
        predictor = new();
    endfunction

    // Thứ tự gọi write() = thứ tự giao dịch. Model có trạng thái nên KHÔNG được đảo thứ tự.
    function void write(dm_seq_item t);
        dm_out_t exp = predictor.step(t.in);

        if (t.out === exp) begin
            pass_count++;
        end
        else begin
            fail_count++;
            `uvm_error("DM_MISMATCH", $sformatf(
                "%s\n  actual  : rom_addr=%08h read=%08h wdata=%08h waddr=%08h\n  expected: rom_addr=%08h read=%08h wdata=%08h waddr=%08h",
                t.convert2string(),
                t.out.rom_address, t.out.read_data, t.out.written_data, t.out.written_address,
                exp.rom_address, exp.read_data, exp.written_data, exp.written_address))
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
