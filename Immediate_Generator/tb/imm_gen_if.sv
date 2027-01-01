interface imm_gen_if(input logic clk);
  logic [19:0] raw_imm = 20'd0;
  logic [6:0]  opcode  = 7'd0;
  logic [31:0] imm;

  // Co kich hoat SVA sau nhip clk dau tien (tranh X luc t=0ps)
  bit sva_en = 0;
  always @(posedge clk) sva_en <= 1'b1;

  clocking drv_cb @(posedge clk);
    output raw_imm, opcode;
  endclocking

  clocking mon_cb @(negedge clk);
    input raw_imm, opcode, imm;
  endclocking

  // =========================================================
  // SYSTEMVERILOG ASSERTIONS (SVA) KIEM TRA TRUC TIEP RTL
  // =========================================================

  // 1. Ngo ra imm khong bao gio duoc chua X/Z
  property p_no_unknown_imm;
    @(negedge clk) disable iff (!sva_en)
    !$isunknown(imm);
  endproperty
  a_no_unknown_imm: assert property (p_no_unknown_imm)
    else $error("[SVA] imm bi gia tri X/Z! opc=%b raw_imm=%h imm=%h", opcode, raw_imm, imm);

  // 2. U-type (LUI, AUIPC): 12 bit thap bat buoc bang 0 va 20 bit cao khop raw_imm
  property p_utype_lower_zero;
    @(negedge clk) disable iff (!sva_en)
    (opcode inside {`OPCODE_LUI, `OPCODE_AUIPC})
    |-> (imm == {raw_imm, 12'b0});
  endproperty
  a_utype_lower_zero: assert property (p_utype_lower_zero)
    else $error("[SVA] U-type imm sai! opc=%b raw_imm=%h imm=%h", opcode, raw_imm, imm);

  // 3. I-type / Load / JALR / Store: sign-extend dung tu bit raw_imm[11]
  property p_is_type_sign_ext;
    @(negedge clk) disable iff (!sva_en)
    (opcode inside {`OPCODE_ITYPE, `OPCODE_LOAD, `OPCODE_JALR, `OPCODE_STORE})
    |-> (imm == {{20{raw_imm[11]}}, raw_imm[11:0]});
  endproperty
  a_is_type_sign_ext: assert property (p_is_type_sign_ext)
    else $error("[SVA] I/S-type sign-extend sai! opc=%b raw_imm=%h imm=%h", opcode, raw_imm, imm);

  // 4. B-type / J-type: LSB (imm[0]) luon phai bang 0 (can le 2-byte)
  property p_bj_type_lsb_zero;
    @(negedge clk) disable iff (!sva_en)
    (opcode inside {`OPCODE_BRANCH, `OPCODE_JAL})
    |-> (imm[0] == 1'b0);
  endproperty
  a_bj_type_lsb_zero: assert property (p_bj_type_lsb_zero)
    else $error("[SVA] B/J-type nhung imm[0] != 0! opc=%b imm=%h", opcode, imm);

endinterface
