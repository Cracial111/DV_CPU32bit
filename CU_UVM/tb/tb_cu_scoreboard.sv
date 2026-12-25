class cu_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(cu_scoreboard)

    uvm_analysis_imp #(cu_seq_item, cu_scoreboard) imp;
    cu_predictor predictor;
    int pass_count, fail_count;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        imp       = new("imp", this);
        predictor = new();          // class thường, không qua factory
    endfunction

    function void write(cu_seq_item t);
        cu_out_t exp = predictor.predict(t.in);

        if (t.out === exp) begin
            pass_count++;
        end
        else begin
            fail_count++;
            `uvm_error("CU_MISMATCH", $sformatf("%s\n  actual  : %s\n  expected: %s",
                t.convert2string(), fmt(t.out), fmt(exp)))
        end
    endfunction

    function string fmt(cu_out_t o);
        return $sformatf(
            "jump=%b branch=%b srcA=%02b srcB=%03b csr_we=%b rf_we=%b wdsel=%03b mr=%b mw=%b stall=%b",
            o.jump, o.branch, o.alu_src_A_select, o.alu_src_B_select,
            o.csr_write_enable, o.register_file_write,
            o.register_file_write_data_select,
            o.memory_read, o.memory_write, o.pc_stall);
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
