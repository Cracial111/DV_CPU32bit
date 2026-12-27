// Reference model (predictor) of PCController.
// Priority, highest first:  pc_stall > trapped > jump > branch_prediction_miss > branch_estimation > pc+4
class pc_controller_predictor extends uvm_object;

    `uvm_object_utils(pc_controller_predictor)

    function new(string name = "pc_controller_predictor");
        super.new(name);
    endfunction

    function bit [31:0] predict(bit stall, bit trap, bit jmp, bit miss, bit est,
                                bit [31:0] pc, bit [31:0] jt, bit [31:0] bt,
                                bit [31:0] bta, bit [31:0] tt);
        if      (stall) return pc;
        else if (trap)  return tt;
        else if (jmp)   return jt;
        else if (miss)  return bta;
        else if (est)   return bt;
        else            return pc + 32'd4;
    endfunction

    // convenience: predict from a unit transaction (pc may be replaced by the EXPECTED pc)
    function bit [31:0] predict_item(pc_controller_seq_item t);
        return predict(t.pc_stall, t.trapped, t.jump, t.branch_prediction_miss, t.branch_estimation,
                       t.pc, t.jump_target, t.branch_target, t.branch_target_actual, t.trap_target);
    endfunction

endclass
