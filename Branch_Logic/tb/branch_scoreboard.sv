// ============================================================================
// Branch_Logic/branch_scoreboard.sv
// ============================================================================
class branch_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(branch_scoreboard)
  uvm_analysis_imp #(branch_item, branch_scoreboard) item_export;

  Branch_Logic_model model;
  int pass_cnt = 0, fail_cnt = 0;

  function new(string name = "branch_scoreboard", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    item_export = new("item_export", this);
    model       = new();
  endfunction

  function void write(branch_item item);
    logic        exp_taken, exp_miss;
    logic [31:0] exp_target;

    model.predict(
      item.branch, item.branch_estimation, item.alu_zero,
      item.funct3, item.pc, item.imm
    );
    exp_taken  = model.get_taken();
    exp_target = model.get_target();
    exp_miss   = model.get_miss();

    if ((item.branch_taken           === exp_taken)  &&
        (item.branch_target_actual   === exp_target) &&
        (item.branch_prediction_miss === exp_miss)) begin
      pass_cnt++;
    end else begin
      fail_cnt++;
      `uvm_error("BR_ERR", $sformatf(
        "br=%b est=%b z=%b f3=%b pc=%h imm=%h | Exp=(t=%b, tgt=%h, m=%b) | Act=(t=%b, tgt=%h, m=%b)",
        item.branch, item.branch_estimation, item.alu_zero, item.funct3, item.pc, item.imm,
        exp_taken, exp_target, exp_miss,
        item.branch_taken, item.branch_target_actual, item.branch_prediction_miss))
    end
  endfunction

  function void report_phase(uvm_phase phase);
    `uvm_info("SCB_REPORT", $sformatf("BRANCH LOGIC SUMMARY: PASS=%0d, FAIL=%0d",
              pass_cnt, fail_cnt), UVM_LOW)
  endfunction
endclass
