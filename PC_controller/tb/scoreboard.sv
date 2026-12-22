// Reference model of PCController (priority, highest first):
//   pc_stall               -> next_pc = pc
//   trapped                -> next_pc = trap_target
//   jump                   -> next_pc = jump_target
//   branch_prediction_miss -> next_pc = branch_target_actual
//   branch_estimation      -> next_pc = branch_target
//   otherwise              -> next_pc = pc + 4
class pc_controller_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(pc_controller_scoreboard)

    uvm_analysis_imp #(pc_controller_seq_item, pc_controller_scoreboard) analysis_export;

    int pass_count;
    int fail_count;

    function new(string name = "pc_controller_scoreboard", uvm_component parent = null);
        super.new(name, parent);
        analysis_export = new("analysis_export", this);
        pass_count = 0;
        fail_count = 0;
    endfunction

    function bit [31:0] calc_expected(pc_controller_seq_item t);
        if      (t.pc_stall)               return t.pc;
        else if (t.trapped)                return t.trap_target;
        else if (t.jump)                   return t.jump_target;
        else if (t.branch_prediction_miss) return t.branch_target_actual;
        else if (t.branch_estimation)      return t.branch_target;
        else                               return t.pc + 32'd4;
    endfunction

    function void write(pc_controller_seq_item t);
        bit [31:0] expected;

        expected = calc_expected(t);

        if (t.next_pc === expected) begin       // === : also catches X / Z
            pass_count++;
            `uvm_info("SCB", {"PASS | ", t.convert2string()}, UVM_HIGH)
        end
        else begin
            fail_count++;
            `uvm_error("SCB", $sformatf("FAIL | %s | expected=%08h", t.convert2string(), expected))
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
