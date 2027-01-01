interface alu_if(input logic clk);
  logic [31:0] src_A  = 32'd0;
  logic [31:0] src_B  = 32'd0;
  logic [3:0]  alu_op = `ALU_OP_NOP;
  logic [31:0] alu_result;
  logic        alu_zero;

  // Co kich hoat SVA sau nhip clk dau tien (tranh X luc t=0ps)
  bit sva_en = 0;
  always @(posedge clk) sva_en <= 1'b1;

  clocking drv_cb @(posedge clk);
    output src_A, src_B, alu_op;
  endclocking

  clocking mon_cb @(negedge clk);
    input src_A, src_B, alu_op, alu_result, alu_zero;
  endclocking

  // =========================================================
  // SYSTEMVERILOG ASSERTIONS (SVA) KIEM TRA TRUC TIEP RTL
  // =========================================================

  // 1. Ngo ra alu_result va alu_zero khong bao gio duoc chua X/Z
  property p_no_unknown_alu_out;
    @(negedge clk) disable iff (!sva_en)
    !$isunknown({alu_result, alu_zero});
  endproperty
  a_no_unknown_alu_out: assert property (p_no_unknown_alu_out)
    else $error("[SVA] ALU output bi X/Z! res=%h zero=%b", alu_result, alu_zero);

  // 2. Co alu_zero phai luon khop voi (alu_result == 0)
  property p_zero_flag_exact;
    @(negedge clk) disable iff (!sva_en)
    (alu_zero == (alu_result == 32'd0));
  endproperty
  a_zero_flag_exact: assert property (p_zero_flag_exact)
    else $error("[SVA] alu_zero sai! res=%h zero=%b", alu_result, alu_zero);

  // 3. Lenh NOP va cac opcode khong hop le (default) bat buoc xuat 0 va alu_zero = 1
  property p_nop_default_zero;
    @(negedge clk) disable iff (!sva_en)
    !(alu_op inside {
      `ALU_OP_ADD, `ALU_OP_SUB, `ALU_OP_AND, `ALU_OP_OR, `ALU_OP_XOR,
      `ALU_OP_SLT, `ALU_OP_SLTU, `ALU_OP_SLL, `ALU_OP_SRL, `ALU_OP_SRA,
      `ALU_OP_ABJ, `ALU_OP_BPA
    })
    |-> (alu_result == 32'd0 && alu_zero == 1'b1);
  endproperty
  a_nop_default_zero: assert property (p_nop_default_zero)
    else $error("[SVA] NOP/Default opcode nhung output != 0! op=%b res=%h z=%b", alu_op, alu_result, alu_zero);

  // 4. Lenh BPA (Bypass A) phai xuat dung src_A
  property p_bpa_passthrough;
    @(negedge clk) disable iff (!sva_en)
    (alu_op == `ALU_OP_BPA) |-> (alu_result == src_A);
  endproperty
  a_bpa_passthrough: assert property (p_bpa_passthrough)
    else $error("[SVA] BPA sai! src_A=%h res=%h", src_A, alu_result);

endinterface
