// ============================================================================
// File: tb_decoder_sequence.sv
// Description: UVM sequence bao phủ đầy đủ 46 lệnh RV32I46F (Directed + Random)
//   - Đủ 10 R-type, 9 I-type, 5 Load, 3 Store, 6 Branch, 2 U-type, 2 Jump,
//     6 Zicsr, 3 System (ECALL, EBREAK, MRET).
//   - Case riêng cho Zicsr (rs1=x0, rd=x0, zimm=0/1/31) & System.
//   - Negative test: FENCE/FENCE.TSO/PAUSE, reserved funct3/funct7,
//     invalid SYSTEM, invalid CSR, instruction[1:0] != 2'b11.
// ============================================================================

class decoder_sequence extends uvm_sequence #(decoder_seq_item);

    `uvm_object_utils(decoder_sequence)

    int unsigned num_random  = 2000;
    int unsigned num_illegal = 100;

    function new(string name = "decoder_sequence");
        super.new(name);
    endfunction

    task send(bit [31:0] inst, string nm = "item_dir");
        decoder_seq_item item;
        item = decoder_seq_item::type_id::create(nm);
        start_item(item);
        item.instruction = inst;
        item.target_inst = decoder_seq_item::decode_inst_enum(inst);
        finish_item(item);
    endtask

    task body();
        decoder_seq_item item;
        bit [6:0] legal_ops[10];

        // ---------- 1. R-type (đủ 10 lệnh + quan hệ thanh ghi) ----------
        send({7'b0000000, 5'd2,  5'd1,  3'b000, 5'd3,  7'(`OPCODE_RTYPE)}, "add");
        send({7'b0100000, 5'd2,  5'd1,  3'b000, 5'd3,  7'(`OPCODE_RTYPE)}, "sub");
        send({7'b0000000, 5'd4,  5'd3,  3'b001, 5'd5,  7'(`OPCODE_RTYPE)}, "sll");
        send({7'b0000000, 5'd5,  5'd4,  3'b010, 5'd6,  7'(`OPCODE_RTYPE)}, "slt");
        send({7'b0000000, 5'd6,  5'd5,  3'b011, 5'd7,  7'(`OPCODE_RTYPE)}, "sltu");
        send({7'b0000000, 5'd7,  5'd6,  3'b100, 5'd8,  7'(`OPCODE_RTYPE)}, "xor");
        send({7'b0000000, 5'd8,  5'd7,  3'b101, 5'd9,  7'(`OPCODE_RTYPE)}, "srl");
        send({7'b0100000, 5'd8,  5'd7,  3'b101, 5'd9,  7'(`OPCODE_RTYPE)}, "sra");
        send({7'b0000000, 5'd9,  5'd8,  3'b110, 5'd10, 7'(`OPCODE_RTYPE)}, "or");
        send({7'b0000000, 5'd31, 5'd0,  3'b111, 5'd31, 7'(`OPCODE_RTYPE)}, "and_rd_eq_rs2");
        send({7'b0000000, 5'd5,  5'd5,  3'b000, 5'd5,  7'(`OPCODE_RTYPE)}, "add_all_eq");

        // ---------- 2. I-type ALU (đủ 9 lệnh + imm biên + shamt 0/31) ----------
        send({12'd5,          5'd1,  3'b000, 5'd4,  7'(`OPCODE_ITYPE)}, "addi_pos");
        send({12'hFFF,        5'd1,  3'b000, 5'd4,  7'(`OPCODE_ITYPE)}, "addi_m1");
        send({12'h7FF,        5'd1,  3'b000, 5'd4,  7'(`OPCODE_ITYPE)}, "addi_max");
        send({12'h800,        5'd1,  3'b000, 5'd4,  7'(`OPCODE_ITYPE)}, "addi_min");
        send({12'h000,        5'd0,  3'b000, 5'd0,  7'(`OPCODE_ITYPE)}, "nop_addi_x0");
        send({12'hFFC,        5'd2,  3'b010, 5'd5,  7'(`OPCODE_ITYPE)}, "slti");
        send({12'h00F,        5'd2,  3'b011, 5'd5,  7'(`OPCODE_ITYPE)}, "sltiu");
        send({12'hAAA,        5'd3,  3'b100, 5'd6,  7'(`OPCODE_ITYPE)}, "xori");
        send({12'h555,        5'd3,  3'b110, 5'd7,  7'(`OPCODE_ITYPE)}, "ori");
        send({12'h0FF,        5'd3,  3'b111, 5'd8,  7'(`OPCODE_ITYPE)}, "andi");
        send({7'b0000000, 5'd0,  5'd10, 3'b001, 5'd10, 7'(`OPCODE_ITYPE)}, "slli_0");
        send({7'b0000000, 5'd31, 5'd10, 3'b001, 5'd11, 7'(`OPCODE_ITYPE)}, "slli_31");
        send({7'b0000000, 5'd1,  5'd10, 3'b101, 5'd12, 7'(`OPCODE_ITYPE)}, "srli_1");
        send({7'b0100000, 5'd31, 5'd10, 3'b101, 5'd13, 7'(`OPCODE_ITYPE)}, "srai_31");

        // ---------- 3. Load (đủ 5 lệnh) ----------
        send({12'd0,   5'd2, 3'b000, 5'd5, 7'(`OPCODE_LOAD)}, "lb");
        send({12'd2,   5'd2, 3'b001, 5'd5, 7'(`OPCODE_LOAD)}, "lh");
        send({12'd8,   5'd2, 3'b010, 5'd5, 7'(`OPCODE_LOAD)}, "lw_pos");
        send({12'hFFC, 5'd2, 3'b010, 5'd5, 7'(`OPCODE_LOAD)}, "lw_neg");
        send({12'd1,   5'd2, 3'b100, 5'd6, 7'(`OPCODE_LOAD)}, "lbu");
        send({12'hFFE, 5'd2, 3'b101, 5'd6, 7'(`OPCODE_LOAD)}, "lhu");

        // ---------- 4. Store (đủ 3 lệnh) ----------
        send({7'd0,       5'd3, 5'd2, 3'b000, 5'd1,    7'(`OPCODE_STORE)}, "sb");
        send({7'd0,       5'd3, 5'd2, 3'b001, 5'd4,    7'(`OPCODE_STORE)}, "sh");
        send({7'd0,       5'd3, 5'd2, 3'b010, 5'd8,    7'(`OPCODE_STORE)}, "sw_pos");
        send({7'b1111111, 5'd3, 5'd2, 3'b010, 5'b11100, 7'(`OPCODE_STORE)}, "sw_neg");

        // ---------- 5. Branch (đủ 6 lệnh) ----------
        send({1'b0, 6'b000000, 5'd2, 5'd1, 3'b000, 4'b0010, 1'b0, 7'(`OPCODE_BRANCH)}, "beq_pos");
        send({1'b1, 6'b111111, 5'd2, 5'd1, 3'b001, 4'b1110, 1'b1, 7'(`OPCODE_BRANCH)}, "bne_neg");
        send({1'b0, 6'b000001, 5'd4, 5'd3, 3'b100, 4'b0000, 1'b0, 7'(`OPCODE_BRANCH)}, "blt");
        send({1'b0, 6'b000001, 5'd4, 5'd3, 3'b101, 4'b0100, 1'b0, 7'(`OPCODE_BRANCH)}, "bge");
        send({1'b0, 6'b000001, 5'd4, 5'd3, 3'b110, 4'b1000, 1'b1, 7'(`OPCODE_BRANCH)}, "bltu");
        send({1'b1, 6'b111110, 5'd4, 5'd3, 3'b111, 4'b1100, 1'b1, 7'(`OPCODE_BRANCH)}, "bgeu");

        // ---------- 6. LUI / AUIPC (2 lệnh) ----------
        send({20'h12345, 5'd6, 7'(`OPCODE_LUI)},   "lui");
        send({20'hFFFFF, 5'd6, 7'(`OPCODE_LUI)},   "lui_max");
        send({20'h00000, 5'd0, 7'(`OPCODE_AUIPC)}, "auipc_zero");
        send({20'h80000, 5'd7, 7'(`OPCODE_AUIPC)}, "auipc_neg");

        // ---------- 7. Jump (JAL / JALR - 2 lệnh) ----------
        send({1'b0, 10'b0000000010, 1'b0, 8'b00000000, 5'd1, 7'(`OPCODE_JAL)}, "jal_pos");
        send({1'b1, 10'b1111111110, 1'b1, 8'b11111111, 5'd1, 7'(`OPCODE_JAL)}, "jal_neg");
        send({12'd4,   5'd1, 3'b000, 5'd0, 7'(`OPCODE_JALR)}, "jalr_pos");
        send({12'hFFC, 5'd1, 3'b000, 5'd1, 7'(`OPCODE_JALR)}, "jalr_neg_rd_eq_rs1");

        // ---------- 8. Zicsr (6 lệnh + corner rs1=x0, rd=x0, zimm=0/1/31) ----------
        send({12'h300, 5'd1,  3'b001, 5'd2, 7'(`OPCODE_ENVIRONMENT)}, "csrrw_mstatus");
        send({12'h305, 5'd0,  3'b001, 5'd3, 7'(`OPCODE_ENVIRONMENT)}, "csrrw_rs1_x0");
        send({12'h340, 5'd4,  3'b001, 5'd0, 7'(`OPCODE_ENVIRONMENT)}, "csrrw_rd_x0");
        send({12'h304, 5'd0,  3'b010, 5'd5, 7'(`OPCODE_ENVIRONMENT)}, "csrrs_rs1_x0_read");
        send({12'h341, 5'd6,  3'b010, 5'd0, 7'(`OPCODE_ENVIRONMENT)}, "csrrs_rd_x0");
        send({12'h342, 5'd7,  3'b011, 5'd8, 7'(`OPCODE_ENVIRONMENT)}, "csrrc");
        send({12'h343, 5'd0,  3'b101, 5'd9, 7'(`OPCODE_ENVIRONMENT)}, "csrrwi_zimm0");
        send({12'h344, 5'd31, 3'b101, 5'd0, 7'(`OPCODE_ENVIRONMENT)}, "csrrwi_zimm31_rd0");
        send({12'h300, 5'd1,  3'b110, 5'd10,7'(`OPCODE_ENVIRONMENT)}, "csrrsi_zimm1");
        send({12'h300, 5'd15, 3'b111, 5'd11,7'(`OPCODE_ENVIRONMENT)}, "csrrci_zimm15");

        // ---------- 9. System (3 lệnh: ECALL, EBREAK, MRET) ----------
        send(32'h00000073, "ecall");
        send(32'h00100073, "ebreak");
        send(32'h30200073, "mret");

        // ---------- 10. Negative / Unsupported Tests ----------
        // FENCE, FENCE.TSO, PAUSE bị loại khỏi RV32I46F -> kiểm tra nhóm unsupported
        send({4'b0000, 4'b1111, 4'b1111, 5'd0, 3'b000, 5'd0, 7'(`OPCODE_FENCE)}, "neg_fence");
        send({4'b1000, 4'b0011, 4'b0011, 5'd0, 3'b000, 5'd0, 7'(`OPCODE_FENCE)}, "neg_fence_tso");
        send({12'h010, 5'd0, 3'b000, 5'd0, 7'(`OPCODE_FENCE)}, "neg_pause");
        // Unsupported opcode
        send(32'h00000000, "neg_opcode_zero");
        // Reserved funct3 / funct7
        send({7'b0000001, 5'd2, 5'd1, 3'b000, 5'd3, 7'(`OPCODE_RTYPE)}, "neg_mul_funct7");
        send({7'b0100000, 5'd5, 5'd1, 3'b001, 5'd3, 7'(`OPCODE_ITYPE)}, "neg_slli_bad_f7");
        send({12'd4, 5'd1, 3'b011, 5'd5, 7'(`OPCODE_LOAD)},  "neg_load_f3_011");
        send({12'd4, 5'd1, 3'b010, 5'd0, 7'(`OPCODE_BRANCH)}, "neg_branch_f3_010");
        send({12'd4, 5'd1, 3'b001, 5'd0, 7'(`OPCODE_JALR)},   "neg_jalr_f3_001");
        // Invalid SYSTEM & CSR
        send({12'h105, 5'd0, 3'b000, 5'd0, 7'(`OPCODE_ENVIRONMENT)}, "neg_wfi_sys");
        send({12'h000, 5'd1, 3'b000, 5'd0, 7'(`OPCODE_ENVIRONMENT)}, "neg_ecall_rs1_nz");
        send({12'h300, 5'd1, 3'b100, 5'd2, 7'(`OPCODE_ENVIRONMENT)}, "neg_csr_f3_100");

        // ---------- 11. Góc biên: 10 opcode hợp lệ với field = 0 và toàn 1 ----------
        legal_ops = '{7'(`OPCODE_LUI),    7'(`OPCODE_AUIPC), 7'(`OPCODE_JAL),
                      7'(`OPCODE_JALR),   7'(`OPCODE_BRANCH),7'(`OPCODE_LOAD),
                      7'(`OPCODE_STORE),  7'(`OPCODE_ITYPE), 7'(`OPCODE_RTYPE),
                      7'(`OPCODE_ENVIRONMENT)};
        foreach (legal_ops[i]) begin
            send({25'h0000000, legal_ops[i]}, "corner_zero");
            send({25'h1FFFFFF, legal_ops[i]}, "corner_ones");
        end

        // ---------- 12. Random đều trên toàn bộ 46 lệnh hợp lệ ----------
        repeat (num_random) begin
            item = decoder_seq_item::type_id::create("item_rand_legal");
            start_item(item);
            item.do_rand_legal();
            finish_item(item);
        end

        // ---------- 13. Random phân loại trên 5 nhóm illegal ----------
        repeat (num_illegal) begin
            item = decoder_seq_item::type_id::create("item_rand_illegal");
            start_item(item);
            item.do_rand_illegal(ILL_NONE);
            finish_item(item);
        end
    endtask

endclass
