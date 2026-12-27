// Compares the DUT with pc_counter_predictor (the reference model lives in the predictor).
class pc_counter_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(pc_counter_scoreboard)

    uvm_analysis_imp #(pc_counter_seq_item, pc_counter_scoreboard) analysis_export;

    pc_counter_predictor predictor;

    int pass_count;
    int fail_count;
    int clk_checks;
    int async_checks;

    function new(string name = "pc_counter_scoreboard", uvm_component parent = null);
        super.new(name, parent);
        analysis_export = new("analysis_export", this);
        pass_count   = 0;
        fail_count   = 0;
        clk_checks   = 0;
        async_checks = 0;
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        predictor = pc_counter_predictor::type_id::create("predictor");
    endfunction

    function void write(pc_counter_seq_item tr);
        case (tr.kind)
            PC_CLK_EDGE:    check_clk_edge(tr);
            PC_ASYNC_RESET: check_async_reset(tr);
        endcase
    endfunction

    // tr.pc = value held BEFORE this edge -> compare with what the predictor expects
    function void check_clk_edge(pc_counter_seq_item tr);
        if (predictor.valid) begin
            clk_checks++;
            compare("CLK_EDGE", tr, tr.pc, predictor.expected_pc);
        end
        predictor.clock_edge(tr.reset, tr.next_pc);
    endfunction

    // reset rose: pc must already be 0
    function void check_async_reset(pc_counter_seq_item tr);
        async_checks++;
        compare("ASYNC_RST", tr, tr.pc, 32'h0);
        predictor.async_reset();
    endfunction

    function void compare(string tag, pc_counter_seq_item tr,
                          logic [31:0] actual, bit [31:0] expected);
        if (actual === expected) begin
            pass_count++;
            `uvm_info("SCB",
                $sformatf("PASS | %s | reset=%0b next_pc=%08h pc=%08h expected=%08h",
                          tag, tr.reset, tr.next_pc, actual, expected), UVM_HIGH)
        end
        else begin
            fail_count++;
            `uvm_error("SCB",
                $sformatf("FAIL | %s | reset=%0b next_pc=%08h pc=%08h expected=%08h",
                          tag, tr.reset, tr.next_pc, actual, expected))
        end
    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("SCB",
            $sformatf("TOTAL=%0d | PASS=%0d | FAIL=%0d  (clk_edge=%0d, async_reset=%0d)",
                      pass_count + fail_count, pass_count, fail_count,
                      clk_checks, async_checks), UVM_NONE)
        if (fail_count == 0 && pass_count > 0) begin
            `uvm_info("SCB", "*** TEST PASSED ***", UVM_NONE)
        end
        else begin
            `uvm_error("SCB", "*** TEST FAILED (mismatch or no check executed) ***")
        end
    endfunction

endclass
