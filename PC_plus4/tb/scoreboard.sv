// Compares the DUT with pc_plus4_predictor.
class pc_plus4_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(pc_plus4_scoreboard)

    uvm_analysis_imp #(pc_plus4_seq_item, pc_plus4_scoreboard) analysis_export;

    pc_plus4_predictor predictor;

    int pass_count;
    int fail_count;

    function new(string name = "pc_plus4_scoreboard", uvm_component parent = null);
        super.new(name, parent);
        analysis_export = new("analysis_export", this);
        pass_count = 0;
        fail_count = 0;
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        predictor = pc_plus4_predictor::type_id::create("predictor");
    endfunction

    function void write(pc_plus4_seq_item t);
        bit [31:0] expected;

        expected = predictor.predict(t.pc);

        if (t.pc_plus_4 === expected) begin     // === : also catches X / Z
            pass_count++;
            `uvm_info("SCB", $sformatf("PASS | pc=%08h pc_plus_4=%08h", t.pc, t.pc_plus_4), UVM_HIGH)
        end
        else begin
            fail_count++;
            `uvm_error("SCB", $sformatf("FAIL | pc=%08h expected=%08h actual=%08h",
                                        t.pc, expected, t.pc_plus_4))
        end
    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("SCB", $sformatf("TOTAL=%0d | PASS=%0d | FAIL=%0d",
                                   pass_count + fail_count, pass_count, fail_count), UVM_NONE)
        if (fail_count == 0 && pass_count > 0) begin
            `uvm_info("SCB", "*** TEST PASSED ***", UVM_NONE)
        end
        else begin
            `uvm_error("SCB", "*** TEST FAILED (mismatch or no check executed) ***")
        end
    endfunction

endclass
