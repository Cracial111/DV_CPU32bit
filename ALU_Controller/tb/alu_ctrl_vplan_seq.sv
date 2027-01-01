class alu_ctrl_vplan_seq extends uvm_sequence #(alu_ctrl_item);
  `uvm_object_utils(alu_ctrl_vplan_seq)
  function new(string name = "alu_ctrl_vplan_seq");
    super.new(name);
  endfunction
  // Ham ho tro gui 1 lenh Directed
  task send_dir(logic [6:0] opc, logic [2:0] f3, logic f7_5, logic i10);
    req = alu_ctrl_item::type_id::create("req");
    start_item(req);
    req.opcode   = opc;
    req.funct3   = f3;
    req.funct7_5 = f7_5;
    req.imm_10   = i10;
    finish_item(req);
  endtask
  task body();
    send_dir(`OPCODE_RTYPE,       `RTYPE_ADDSUB, 1'b1, 1'b0); // 1. R-type SUB (phan biet ADD/SUB qua funct7_5)
    send_dir(`OPCODE_RTYPE,       `RTYPE_SR,     1'b1, 1'b0); // 2. R-type SRA (phan biet SRL/SRA qua funct7_5)
    send_dir(`OPCODE_ITYPE,       `ITYPE_SRXI,   1'b0, 1'b1); // 3. I-type SRAI (phan biet SRLI/SRAI qua imm_10)
    send_dir(`OPCODE_BRANCH,      3'b010,        1'b0, 1'b0); // 4. Branch funct3 khong hop le -> ALU_OP_NOP
    send_dir(`OPCODE_ENVIRONMENT, 3'b000,        1'b0, 1'b0); // 5. CSR/Env ECALL/EBREAK (funct3=000) -> ALU_OP_NOP
    send_dir(7'b0101010,          3'b000,        1'b0, 1'b0); // 6. Invalid Opcode -> ALU_OP_NOP
    repeat (1000) begin
      req = alu_ctrl_item::type_id::create("req");
      start_item(req);
      assert(req.randomize());
      finish_item(req);
    end
  endtask
endclass
