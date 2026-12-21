// ============================================================================
// ALU/alu_scoreboard.sv
// ============================================================================
class alu_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(alu_scoreboard)
  uvm_analysis_imp #(alu_item, alu_scoreboard) item_export;

  ALU_model model;
  int pass_cnt = 0, fail_cnt = 0;

  function new(string name = "alu_scoreboard", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    item_export = new("item_export", this);
    model       = new();
  endfunction

  function void write(alu_item item);
    logic [31:0] exp_res;
    logic        exp_zero;
    model.set_operands(item.src_A, item.src_B, item.alu_op);
    exp_res  = model.get_alu_result_expected();
    exp_zero = model.get_alu_zero_expected();

    if ((item.alu_result === exp_res) && (item.alu_zero === exp_zero)) begin
      pass_cnt++;
    end else begin
      fail_cnt++;
      `uvm_error("ALU_ERR", $sformatf("Op=%b A=%h B=%h | Exp=(%h, z=%b) | Act=(%h, z=%b)",
                 item.alu_op, item.src_A, item.src_B, exp_res, exp_zero, item.alu_result, item.alu_zero))
    end
  endfunction

  function void report_phase(uvm_phase phase);
    `uvm_info("SCB_REPORT", $sformatf("ALU SUMMARY: PASS=%0d, FAIL=%0d",
              pass_cnt, fail_cnt), UVM_LOW)
  endfunction
endclass
