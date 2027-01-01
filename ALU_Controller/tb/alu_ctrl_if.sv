interface alu_ctrl_if(input logic clk);
  logic [6:0] opcode   = 7'b0;
  logic [2:0] funct3   = 3'b0;
  logic       funct7_5 = 1'b0;
  logic       imm_10   = 1'b0;
  logic [3:0] alu_op;

  // Co kich hoat SVA sau nhip clk dau tien (tranh X luc t=0ps)
  bit sva_en = 0;
  always @(posedge clk) sva_en <= 1'b1;

  clocking drv_cb @(posedge clk);
    output opcode, funct3, funct7_5, imm_10;
  endclocking

  clocking mon_cb @(negedge clk);
    input opcode, funct3, funct7_5, imm_10, alu_op;
  endclocking

  // =========================================================
  // SYSTEMVERILOG ASSERTIONS (SVA) KIEM TRA TRUC TIEP RTL
  // =========================================================

  // 1. alu_op khong bao gio duoc chua X/Z
  property p_no_unknown_alu_op;
    @(negedge clk) disable iff (!sva_en)
    !$isunknown(alu_op);
  endproperty
  a_no_unknown_alu_op: assert property (p_no_unknown_alu_op)
    else $error("[SVA] alu_op bi gia tri X/Z!");

  // 2. Nhom lenh tinh dia chi & bo nho bat buoc xuat ALU_OP_ADD
  property p_mem_jump_must_add;
    @(negedge clk) disable iff (!sva_en)
    (opcode inside {`OPCODE_AUIPC, `OPCODE_JAL, `OPCODE_JALR, `OPCODE_LOAD, `OPCODE_STORE})
    |-> (alu_op == `ALU_OP_ADD);
  endproperty
  a_mem_jump_must_add: assert property (p_mem_jump_must_add)
    else $error("[SVA] Lenh Load/Store/AUIPC/JAL/JALR nhung alu_op != ALU_OP_ADD (opc=%b, alu_op=%b)", opcode, alu_op);

  // 3. Opcode khong hop le bat buoc xuat ALU_OP_NOP
  property p_invalid_opcode_nop;
    @(negedge clk) disable iff (!sva_en)
    !(opcode inside {
      `OPCODE_AUIPC, `OPCODE_JAL, `OPCODE_JALR, `OPCODE_BRANCH,
      `OPCODE_LOAD, `OPCODE_STORE, `OPCODE_ITYPE, `OPCODE_RTYPE, `OPCODE_ENVIRONMENT
    })
    |-> (alu_op == `ALU_OP_NOP);
  endproperty
  a_invalid_opcode_nop: assert property (p_invalid_opcode_nop)
    else $error("[SVA] Invalid opcode nhung alu_op != ALU_OP_NOP (opc=%b, alu_op=%b)", opcode, alu_op);

  // 4. Branch voi funct3 khong hop le bat buoc xuat ALU_OP_NOP
  property p_invalid_branch_f3_nop;
    @(negedge clk) disable iff (!sva_en)
    (opcode == `OPCODE_BRANCH && (funct3 inside {3'b010, 3'b011}))
    |-> (alu_op == `ALU_OP_NOP);
  endproperty
  a_invalid_branch_f3_nop: assert property (p_invalid_branch_f3_nop)
    else $error("[SVA] Branch funct3 khong hop le nhung alu_op != ALU_OP_NOP (f3=%b, alu_op=%b)", funct3, alu_op);

endinterface
