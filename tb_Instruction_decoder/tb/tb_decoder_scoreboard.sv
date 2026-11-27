// ============================================================================
// File: tb_decoder_scoreboard.sv
// Description: UVM Scoreboard cho RV32I46F Instruction Decoder
//   - Loại bỏ OPCODE_FENCE khỏi nhóm hợp lệ (đưa về default / unsupported).
//   - Tách riêng OPCODE_ENVIRONMENT (Zicsr + ECALL/EBREAK/MRET) khỏi I-type.
//   - LƯU Ý XÁC NHẬN VỚI RTL: Khi gặp lệnh illegal/unsupported, cần kiểm tra
//     RTL Instruction_Decoder giữ các output = 0 hay vẫn cắt bit theo opcode.
// ============================================================================

class decoder_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(decoder_scoreboard)

    uvm_analysis_imp #(decoder_seq_item, decoder_scoreboard) imp;

    int pass_count    = 0;
    int fail_count    = 0;
    int legal_count   = 0;
    int illegal_count = 0;

    function new(string name = "decoder_scoreboard",
                 uvm_component parent = null);
        super.new(name, parent);
        imp = new("imp", this);
    endfunction

    function automatic decoder_seq_item reference_model(bit [31:0] inst);
        decoder_seq_item exp;
        exp = decoder_seq_item::type_id::create("exp");

        exp.instruction = inst;
        exp.opcode  = inst[6:0];
        exp.funct3  = 0;
        exp.funct7  = 0;
        exp.rs1     = 0;
        exp.rs2     = 0;
        exp.rd      = 0;
        exp.raw_imm = 0;

        case (inst[6:0])

            `OPCODE_LUI, `OPCODE_AUIPC: begin
                exp.rd      = inst[11:7];
                exp.raw_imm = inst[31:12];
            end

            `OPCODE_JAL: begin
                exp.rd = inst[11:7];
                exp.raw_imm = {
                    inst[31], inst[19:12],
                    inst[20], inst[30:21]
                };
            end

            `OPCODE_JALR,
            `OPCODE_LOAD,
            `OPCODE_ITYPE: begin
                exp.rd      = inst[11:7];
                exp.funct3  = inst[14:12];
                exp.rs1     = inst[19:15];
                exp.raw_imm = {8'b0, inst[31:20]};
            end

            // Tách riêng ENVIRONMENT (Zicsr + ECALL/EBREAK/MRET) khỏi I-type
            // Lưu ý: Cần đối chiếu RTL xem có xuất csr_addr/zimm riêng hay dùng raw_imm/rs1
            `OPCODE_ENVIRONMENT: begin
                exp.rd      = inst[11:7];
                exp.funct3  = inst[14:12];
                exp.rs1     = inst[19:15];      // rs1 hoặc zimm[4:0] (với CSRR*I)
                exp.raw_imm = {8'b0, inst[31:20]}; // csr[11:0] hoặc 000/001/302
            end

            `OPCODE_BRANCH: begin
                exp.funct3  = inst[14:12];
                exp.rs1     = inst[19:15];
                exp.rs2     = inst[24:20];
                exp.raw_imm = {
                    8'b0,
                    inst[31], inst[7],
                    inst[30:25], inst[11:8]
                };
            end

            `OPCODE_STORE: begin
                exp.funct3  = inst[14:12];
                exp.rs1     = inst[19:15];
                exp.rs2     = inst[24:20];
                exp.raw_imm = {
                    8'b0, inst[31:25], inst[11:7]
                };
            end

            `OPCODE_RTYPE: begin
                exp.rd     = inst[11:7];
                exp.funct3 = inst[14:12];
                exp.rs1    = inst[19:15];
                exp.rs2    = inst[24:20];
                exp.funct7 = inst[31:25];
            end

            default: begin
                // Bao gồm OPCODE_FENCE (bị loại khỏi RV32I46F) và opcode không hỗ trợ
                // Các output ngoài opcode giữ bằng 0
            end

        endcase

        return exp;
    endfunction

    function void write(decoder_seq_item actual);
        decoder_seq_item expected;
        rv32i46f_inst_e  inst_e;

        inst_e   = decoder_seq_item::decode_inst_enum(actual.instruction);
        expected = reference_model(actual.instruction);

        if (inst_e == INST_ILLEGAL) illegal_count++;
        else                        legal_count++;

        if (
            actual.opcode  !== expected.opcode  ||
            actual.funct3  !== expected.funct3  ||
            actual.funct7  !== expected.funct7  ||
            actual.rs1     !== expected.rs1     ||
            actual.rs2     !== expected.rs2     ||
            actual.rd      !== expected.rd      ||
            actual.raw_imm !== expected.raw_imm
        ) begin
            fail_count++;
            `uvm_error("DECODER_MISMATCH",
                $sformatf(
                    "FAIL inst=%08h (%s) | opcode act=%02h exp=%02h | f3 act=%01h exp=%01h | f7 act=%02h exp=%02h | rd act=%0d exp=%0d | rs1 act=%0d exp=%0d | rs2 act=%0d exp=%0d | raw_imm act=%05h exp=%05h",
                    actual.instruction, inst_e.name(),
                    actual.opcode,  expected.opcode,
                    actual.funct3,  expected.funct3,
                    actual.funct7,  expected.funct7,
                    actual.rd,      expected.rd,
                    actual.rs1,     expected.rs1,
                    actual.rs2,     expected.rs2,
                    actual.raw_imm, expected.raw_imm
                )
            );
        end
        else begin
            pass_count++;
            `uvm_info("DECODER_PASS",
                $sformatf("PASS inst=%08h (%s)", actual.instruction, inst_e.name()),
                UVM_MEDIUM
            );
        end
    endfunction

    function void check_phase(uvm_phase phase);
        super.check_phase(phase);
        if (pass_count == 0)
            `uvm_error("ZERO_TXN",
                $sformatf("No passing transaction observed (PASS=%0d FAIL=%0d)",
                          pass_count, fail_count))
    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("SUMMARY",
            $sformatf("PASS=%0d FAIL=%0d (Legal=%0d Illegal=%0d)",
                      pass_count, fail_count, legal_count, illegal_count),
            UVM_NONE)
    endfunction

endclass
