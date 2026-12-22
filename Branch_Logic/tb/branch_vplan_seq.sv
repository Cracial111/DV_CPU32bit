// ============================================================================
// Branch_Logic/branch_vplan_seq.sv
// ============================================================================
class branch_vplan_seq extends uvm_sequence #(branch_item);
  `uvm_object_utils(branch_vplan_seq)

  function new(string name = "branch_vplan_seq");
    super.new(name);
  endfunction

  task body();
    // 1. Exhaustive sweep toan bo 64 to hop control (2^6 = 64)
    //    {branch, branch_estimation, alu_zero, funct3[2:0]}
    for (int i = 0; i < 64; i++) begin
      req = branch_item::type_id::create("req");
      start_item(req);
      assert(req.randomize());
      {req.branch, req.branch_estimation, req.alu_zero, req.funct3} = i[5:0];
      finish_item(req);
    end

    // 2. Random stress them 200 giao dich de phu Toggle Coverage cho pc & imm
    repeat (200) begin
      req = branch_item::type_id::create("req");
      start_item(req);
      assert(req.randomize());
      finish_item(req);
    end
  endtask
endclass
