// ============================================================================
// File: tb_decoder_seq_item.sv
// Description: UVM sequence item cho Instruction Decoder kiến trúc RV32I46F
//   (46 lệnh: RV32I 37 lệnh + Zicsr 6 lệnh + System 3 lệnh: ECALL/EBREAK/MRET)
//   - Loại bỏ FENCE / FENCE.TSO / PAUSE khỏi nhóm lệnh hợp lệ.
//   - Hỗ trợ random bằng $urandom (không cần license svverification).
//   - Có sẵn block `ifdef USE_SV_CONSTRAINTS nếu môi trường có license.
// ============================================================================

typedef enum int {
    // R-type (10)
    INST_ADD = 0, INST_SUB, INST_SLL, INST_SLT, INST_SLTU,
    INST_XOR, INST_SRL, INST_SRA, INST_OR, INST_AND,
    // I-type ALU (9)
    INST_ADDI, INST_SLTI, INST_SLTIU, INST_XORI, INST_ORI, INST_ANDI,
    INST_SLLI, INST_SRLI, INST_SRAI,
    // Load (5)
    INST_LB, INST_LH, INST_LW, INST_LBU, INST_LHU,
    // Store (3)
    INST_SB, INST_SH, INST_SW,
    // Branch (6)
    INST_BEQ, INST_BNE, INST_BLT, INST_BGE, INST_BLTU, INST_BGEU,
    // U-type (2)
    INST_LUI, INST_AUIPC,
    // Jump (2)
    INST_JAL, INST_JALR,
    // Zicsr (6)
    INST_CSRRW, INST_CSRRS, INST_CSRRC,
    INST_CSRRWI, INST_CSRRSI, INST_CSRRCI,
    // System (3)
    INST_ECALL, INST_EBREAK, INST_MRET,
    // Illegal / Unsupported
    INST_ILLEGAL
} rv32i46f_inst_e;

typedef enum int {
    GRP_RTYPE = 0,
    GRP_ITYPE,
    GRP_LOAD,
    GRP_STORE,
    GRP_BRANCH,
    GRP_UTYPE,
    GRP_JUMP,
    GRP_ZICSR,
    GRP_SYSTEM,
    GRP_ILLEGAL
} inst_group_e;

typedef enum int {
    ILL_NONE = 0,
    ILL_BAD_LOW_BITS,       // instruction[1:0] != 2'b11
    ILL_UNSUPPORTED_OPCODE, // opcode không hỗ trợ (bao gồm FENCE/FENCE.TSO/PAUSE)
    ILL_RESERVED_FUNCT,     // opcode hợp lệ nhưng sai funct3 hoặc funct7/imm[11:5]
    ILL_INVALID_SYSTEM,     // SYSTEM (funct3=0) nhưng sai imm12 hoặc rs1/rd != 0
    ILL_INVALID_CSR         // Zicsr sai funct3 (3'b100) hoặc CSR address không hợp lệ
} illegal_type_e;

class decoder_seq_item extends uvm_sequence_item;

    // Input tới DUT
`ifdef USE_SV_CONSTRAINTS
    rand bit [31:0] instruction;
    rand rv32i46f_inst_e target_inst;
`else
    bit [31:0]      instruction;
    rv32i46f_inst_e target_inst;
`endif

    // Output của DUT: dùng 4-state để giữ X/Z
    logic [6:0]  opcode;
    logic [2:0]  funct3;
    logic [6:0]  funct7;
    logic [4:0]  rs1;
    logic [4:0]  rs2;
    logic [4:0]  rd;
    logic [19:0] raw_imm;

    // Danh sách CSR M-mode chuẩn thường gặp (cần đối chiếu lại với RTL CSR file)
    static bit [11:0] supported_csrs[8] = '{
        12'h300, // mstatus
        12'h304, // mie
        12'h305, // mtvec
        12'h340, // mscratch
        12'h341, // mepc
        12'h342, // mcause
        12'h343, // mtval
        12'h344  // mip
    };

    `uvm_object_utils(decoder_seq_item)

    function new(string name = "decoder_seq_item");
        super.new(name);
    endfunction

    // ------------------------------------------------------------------------
    // Hàm phân loại instruction -> enum 46 lệnh + nguyên nhân illegal
    // ------------------------------------------------------------------------
    static function rv32i46f_inst_e decode_inst_enum(bit [31:0] inst);
        bit [6:0]  op = inst[6:0];
        bit [2:0]  f3 = inst[14:12];
        bit [6:0]  f7 = inst[31:25];
        bit [11:0] i12 = inst[31:20];
        bit [4:0]  r1 = inst[19:15];
        bit [4:0]  r_d = inst[11:7];

        if (op[1:0] != 2'b11) return INST_ILLEGAL;

        case (op)
            `OPCODE_LUI:   return INST_LUI;
            `OPCODE_AUIPC: return INST_AUIPC;
            `OPCODE_JAL:   return INST_JAL;
            `OPCODE_JALR:  return (f3 == 3'b000) ? INST_JALR : INST_ILLEGAL;

            `OPCODE_BRANCH: begin
                case (f3)
                    3'b000: return INST_BEQ;
                    3'b001: return INST_BNE;
                    3'b100: return INST_BLT;
                    3'b101: return INST_BGE;
                    3'b110: return INST_BLTU;
                    3'b111: return INST_BGEU;
                    default: return INST_ILLEGAL;
                endcase
            end

            `OPCODE_LOAD: begin
                case (f3)
                    3'b000: return INST_LB;
                    3'b001: return INST_LH;
                    3'b010: return INST_LW;
                    3'b100: return INST_LBU;
                    3'b101: return INST_LHU;
                    default: return INST_ILLEGAL;
                endcase
            end

            `OPCODE_STORE: begin
                case (f3)
                    3'b000: return INST_SB;
                    3'b001: return INST_SH;
                    3'b010: return INST_SW;
                    default: return INST_ILLEGAL;
                endcase
            end

            `OPCODE_ITYPE: begin
                case (f3)
                    3'b000: return INST_ADDI;
                    3'b010: return INST_SLTI;
                    3'b011: return INST_SLTIU;
                    3'b100: return INST_XORI;
                    3'b110: return INST_ORI;
                    3'b111: return INST_ANDI;
                    3'b001: return (f7 == 7'b0000000) ? INST_SLLI : INST_ILLEGAL;
                    3'b101: begin
                        if (f7 == 7'b0000000)      return INST_SRLI;
                        else if (f7 == 7'b0100000) return INST_SRAI;
                        else                       return INST_ILLEGAL;
                    end
                    default: return INST_ILLEGAL;
                endcase
            end

            `OPCODE_RTYPE: begin
                case (f3)
                    3'b000: return (f7 == 7'b0000000) ? INST_ADD :
                                   (f7 == 7'b0100000) ? INST_SUB : INST_ILLEGAL;
                    3'b001: return (f7 == 7'b0000000) ? INST_SLL  : INST_ILLEGAL;
                    3'b010: return (f7 == 7'b0000000) ? INST_SLT  : INST_ILLEGAL;
                    3'b011: return (f7 == 7'b0000000) ? INST_SLTU : INST_ILLEGAL;
                    3'b100: return (f7 == 7'b0000000) ? INST_XOR  : INST_ILLEGAL;
                    3'b101: return (f7 == 7'b0000000) ? INST_SRL :
                                   (f7 == 7'b0100000) ? INST_SRA : INST_ILLEGAL;
                    3'b110: return (f7 == 7'b0000000) ? INST_OR   : INST_ILLEGAL;
                    3'b111: return (f7 == 7'b0000000) ? INST_AND  : INST_ILLEGAL;
                    default: return INST_ILLEGAL;
                endcase
            end

            `OPCODE_ENVIRONMENT: begin
                case (f3)
                    3'b000: begin
                        if (r1 != 5'd0 || r_d != 5'd0) return INST_ILLEGAL;
                        case (i12)
                            12'h000: return INST_ECALL;
                            12'h001: return INST_EBREAK;
                            12'h302: return INST_MRET;
                            default: return INST_ILLEGAL;
                        endcase
                    end
                    3'b001: return INST_CSRRW;
                    3'b010: return INST_CSRRS;
                    3'b011: return INST_CSRRC;
                    3'b101: return INST_CSRRWI;
                    3'b110: return INST_CSRRSI;
                    3'b111: return INST_CSRRCI;
                    default: return INST_ILLEGAL; // 3'b100 reserved
                endcase
            end

            default: return INST_ILLEGAL; // Bao gồm OPCODE_FENCE và các opcode khác
        endcase
    endfunction

    static function illegal_type_e classify_illegal(bit [31:0] inst);
        bit [6:0]  op = inst[6:0];
        bit [2:0]  f3 = inst[14:12];

        if (decode_inst_enum(inst) != INST_ILLEGAL) return ILL_NONE;
        if (op[1:0] != 2'b11) return ILL_BAD_LOW_BITS;

        case (op)
            `OPCODE_JALR, `OPCODE_BRANCH, `OPCODE_LOAD,
            `OPCODE_STORE, `OPCODE_ITYPE, `OPCODE_RTYPE:
                return ILL_RESERVED_FUNCT;
            `OPCODE_ENVIRONMENT: begin
                if (f3 == 3'b000) return ILL_INVALID_SYSTEM;
                else              return ILL_INVALID_CSR;
            end
            default:
                return ILL_UNSUPPORTED_OPCODE; // Gồm OPCODE_FENCE, opcode lạ
        endcase
    endfunction

    static function inst_group_e get_inst_group(rv32i46f_inst_e inst_e);
        case (inst_e)
            INST_ADD, INST_SUB, INST_SLL, INST_SLT, INST_SLTU,
            INST_XOR, INST_SRL, INST_SRA, INST_OR, INST_AND:       return GRP_RTYPE;
            INST_ADDI, INST_SLTI, INST_SLTIU, INST_XORI, INST_ORI,
            INST_ANDI, INST_SLLI, INST_SRLI, INST_SRAI:            return GRP_ITYPE;
            INST_LB, INST_LH, INST_LW, INST_LBU, INST_LHU:         return GRP_LOAD;
            INST_SB, INST_SH, INST_SW:                             return GRP_STORE;
            INST_BEQ, INST_BNE, INST_BLT, INST_BGE, INST_BLTU,
            INST_BGEU:                                             return GRP_BRANCH;
            INST_LUI, INST_AUIPC:                                  return GRP_UTYPE;
            INST_JAL, INST_JALR:                                   return GRP_JUMP;
            INST_CSRRW, INST_CSRRS, INST_CSRRC,
            INST_CSRRWI, INST_CSRRSI, INST_CSRRCI:                 return GRP_ZICSR;
            INST_ECALL, INST_EBREAK, INST_MRET:                    return GRP_SYSTEM;
            default:                                               return GRP_ILLEGAL;
        endcase
    endfunction

    // ------------------------------------------------------------------------
    // Random có ràng buộc bằng $urandom (không cần license svverification)
    // ------------------------------------------------------------------------
    function bit [4:0] rand_reg_biased();
        int sel = $urandom_range(9, 0);
        case (sel)
            0:       return 5'd0;                    // x0 (10%)
            1:       return 5'd31;                   // x31 (10%)
            2, 3:    return $urandom_range(15, 1);   // x1-x15
            default: return $urandom_range(30, 16);  // x16-x30
        endcase
    endfunction

    function bit [11:0] rand_csr_addr();
        return supported_csrs[$urandom_range(7, 0)];
    endfunction

    // Tạo lệnh hợp lệ cho đúng 1 trong 46 lệnh
    function void do_rand_inst(rv32i46f_inst_e inst_e);
        bit [4:0]  r_d  = rand_reg_biased();
        bit [4:0]  r_1  = rand_reg_biased();
        bit [4:0]  r_2  = rand_reg_biased();
        bit [11:0] imm12 = $urandom();
        bit [19:0] imm20 = $urandom();
        bit [4:0]  shamt = $urandom_range(31, 0);
        bit [11:0] csr   = rand_csr_addr();

        // Đôi khi ép quan hệ thanh ghi (rd==rs1, rs1==rs2, rd==rs2) để hit cross
        case ($urandom_range(7, 0))
            0: r_d = r_1;
            1: r_d = r_2;
            2: r_2 = r_1;
            default: ;
        endcase

        target_inst = inst_e;
        case (inst_e)
            // R-type
            INST_ADD:  instruction = {7'b0000000, r_2, r_1, 3'b000, r_d, 7'(`OPCODE_RTYPE)};
            INST_SUB:  instruction = {7'b0100000, r_2, r_1, 3'b000, r_d, 7'(`OPCODE_RTYPE)};
            INST_SLL:  instruction = {7'b0000000, r_2, r_1, 3'b001, r_d, 7'(`OPCODE_RTYPE)};
            INST_SLT:  instruction = {7'b0000000, r_2, r_1, 3'b010, r_d, 7'(`OPCODE_RTYPE)};
            INST_SLTU: instruction = {7'b0000000, r_2, r_1, 3'b011, r_d, 7'(`OPCODE_RTYPE)};
            INST_XOR:  instruction = {7'b0000000, r_2, r_1, 3'b100, r_d, 7'(`OPCODE_RTYPE)};
            INST_SRL:  instruction = {7'b0000000, r_2, r_1, 3'b101, r_d, 7'(`OPCODE_RTYPE)};
            INST_SRA:  instruction = {7'b0100000, r_2, r_1, 3'b101, r_d, 7'(`OPCODE_RTYPE)};
            INST_OR:   instruction = {7'b0000000, r_2, r_1, 3'b110, r_d, 7'(`OPCODE_RTYPE)};
            INST_AND:  instruction = {7'b0000000, r_2, r_1, 3'b111, r_d, 7'(`OPCODE_RTYPE)};

            // I-type ALU
            INST_ADDI:  instruction = {imm12, r_1, 3'b000, r_d, 7'(`OPCODE_ITYPE)};
            INST_SLTI:  instruction = {imm12, r_1, 3'b010, r_d, 7'(`OPCODE_ITYPE)};
            INST_SLTIU: instruction = {imm12, r_1, 3'b011, r_d, 7'(`OPCODE_ITYPE)};
            INST_XORI:  instruction = {imm12, r_1, 3'b100, r_d, 7'(`OPCODE_ITYPE)};
            INST_ORI:   instruction = {imm12, r_1, 3'b110, r_d, 7'(`OPCODE_ITYPE)};
            INST_ANDI:  instruction = {imm12, r_1, 3'b111, r_d, 7'(`OPCODE_ITYPE)};
            INST_SLLI:  instruction = {7'b0000000, shamt, r_1, 3'b001, r_d, 7'(`OPCODE_ITYPE)};
            INST_SRLI:  instruction = {7'b0000000, shamt, r_1, 3'b101, r_d, 7'(`OPCODE_ITYPE)};
            INST_SRAI:  instruction = {7'b0100000, shamt, r_1, 3'b101, r_d, 7'(`OPCODE_ITYPE)};

            // Load
            INST_LB:  instruction = {imm12, r_1, 3'b000, r_d, 7'(`OPCODE_LOAD)};
            INST_LH:  instruction = {imm12, r_1, 3'b001, r_d, 7'(`OPCODE_LOAD)};
            INST_LW:  instruction = {imm12, r_1, 3'b010, r_d, 7'(`OPCODE_LOAD)};
            INST_LBU: instruction = {imm12, r_1, 3'b100, r_d, 7'(`OPCODE_LOAD)};
            INST_LHU: instruction = {imm12, r_1, 3'b101, r_d, 7'(`OPCODE_LOAD)};

            // Store
            INST_SB: instruction = {imm12[11:5], r_2, r_1, 3'b000, imm12[4:0], 7'(`OPCODE_STORE)};
            INST_SH: instruction = {imm12[11:5], r_2, r_1, 3'b001, imm12[4:0], 7'(`OPCODE_STORE)};
            INST_SW: instruction = {imm12[11:5], r_2, r_1, 3'b010, imm12[4:0], 7'(`OPCODE_STORE)};

            // Branch
            INST_BEQ:  instruction = {imm12[11], imm12[9:4], r_2, r_1, 3'b000, imm12[3:0], imm12[10], 7'(`OPCODE_BRANCH)};
            INST_BNE:  instruction = {imm12[11], imm12[9:4], r_2, r_1, 3'b001, imm12[3:0], imm12[10], 7'(`OPCODE_BRANCH)};
            INST_BLT:  instruction = {imm12[11], imm12[9:4], r_2, r_1, 3'b100, imm12[3:0], imm12[10], 7'(`OPCODE_BRANCH)};
            INST_BGE:  instruction = {imm12[11], imm12[9:4], r_2, r_1, 3'b101, imm12[3:0], imm12[10], 7'(`OPCODE_BRANCH)};
            INST_BLTU: instruction = {imm12[11], imm12[9:4], r_2, r_1, 3'b110, imm12[3:0], imm12[10], 7'(`OPCODE_BRANCH)};
            INST_BGEU: instruction = {imm12[11], imm12[9:4], r_2, r_1, 3'b111, imm12[3:0], imm12[10], 7'(`OPCODE_BRANCH)};

            // U-type
            INST_LUI:   instruction = {imm20, r_d, 7'(`OPCODE_LUI)};
            INST_AUIPC: instruction = {imm20, r_d, 7'(`OPCODE_AUIPC)};

            // Jump
            INST_JAL:  instruction = {imm20[19], imm20[9:0], imm20[10], imm20[18:11], r_d, 7'(`OPCODE_JAL)};
            INST_JALR: instruction = {imm12, r_1, 3'b000, r_d, 7'(`OPCODE_JALR)};

            // Zicsr
            INST_CSRRW:  instruction = {csr, r_1,   3'b001, r_d, 7'(`OPCODE_ENVIRONMENT)};
            INST_CSRRS:  instruction = {csr, r_1,   3'b010, r_d, 7'(`OPCODE_ENVIRONMENT)};
            INST_CSRRC:  instruction = {csr, r_1,   3'b011, r_d, 7'(`OPCODE_ENVIRONMENT)};
            INST_CSRRWI: instruction = {csr, shamt, 3'b101, r_d, 7'(`OPCODE_ENVIRONMENT)};
            INST_CSRRSI: instruction = {csr, shamt, 3'b110, r_d, 7'(`OPCODE_ENVIRONMENT)};
            INST_CSRRCI: instruction = {csr, shamt, 3'b111, r_d, 7'(`OPCODE_ENVIRONMENT)};

            // System
            INST_ECALL:  instruction = 32'h00000073;
            INST_EBREAK: instruction = 32'h00100073;
            INST_MRET:   instruction = 32'h30200073;

            default:     instruction = 32'h00000013; // NOP fallback
        endcase
    endfunction

    // Random đều trên toàn bộ 46 lệnh hợp lệ
    function void do_rand_legal();
        int idx = $urandom_range(45, 0);
        do_rand_inst(rv32i46f_inst_e'(idx));
    endfunction

    // Random các nhóm illegal phân loại rõ ràng
    function void do_rand_illegal(illegal_type_e kind = ILL_NONE);
        illegal_type_e sel_kind;
        bit [2:0] bad_f3;
        bit [6:0] bad_f7;
        bit [6:0] bad_op;

        if (kind == ILL_NONE)
            sel_kind = illegal_type_e'($urandom_range(5, 1));
        else
            sel_kind = kind;

        target_inst = INST_ILLEGAL;
        instruction = $urandom();

        case (sel_kind)
            ILL_BAD_LOW_BITS: begin
                instruction[1:0] = $urandom_range(2, 0); // 00, 01, 10
            end

            ILL_UNSUPPORTED_OPCODE: begin
                // Chọn OPCODE_FENCE (bị loại khỏi RV32I46F) hoặc opcode ngoài danh sách 10 opcode hợp lệ
                bit [6:0] bad_ops[5] = '{
                    7'(`OPCODE_FENCE), 7'b0101111, 7'b1010011, 7'b0000011 | 7'b0001000, 7'b1111111
                };
                bad_op = bad_ops[$urandom_range(4, 0)];
                instruction[6:0] = bad_op;
            end

            ILL_RESERVED_FUNCT: begin
                case ($urandom_range(4, 0))
                    0: begin // JALR với funct3 != 000
                        instruction[6:0]   = 7'(`OPCODE_JALR);
                        instruction[14:12] = $urandom_range(7, 1);
                    end
                    1: begin // LOAD với funct3 = 011, 110, 111
                        bit [2:0] lf3[3] = '{3'b011, 3'b110, 3'b111};
                        instruction[6:0]   = 7'(`OPCODE_LOAD);
                        instruction[14:12] = lf3[$urandom_range(2, 0)];
                    end
                    2: begin // STORE với funct3 >= 011
                        instruction[6:0]   = 7'(`OPCODE_STORE);
                        instruction[14:12] = $urandom_range(7, 3);
                    end
                    3: begin // BRANCH với funct3 = 010, 011
                        instruction[6:0]   = 7'(`OPCODE_BRANCH);
                        instruction[14:12] = ($urandom_range(1, 0)) ? 3'b010 : 3'b011;
                    end
                    default: begin // R-type hoặc Shift-I với funct7 sai
                        instruction[6:0]   = ($urandom_range(1, 0)) ? 7'(`OPCODE_RTYPE) : 7'(`OPCODE_ITYPE);
                        instruction[14:12] = ($urandom_range(1, 0)) ? 3'b001 : 3'b101;
                        bad_f7             = 7'b0000001; // M-ext funct7 hoặc bit lạ
                        instruction[31:25] = bad_f7;
                    end
                endcase
            end

            ILL_INVALID_SYSTEM: begin
                instruction[6:0]   = 7'(`OPCODE_ENVIRONMENT);
                instruction[14:12] = 3'b000;
                if ($urandom_range(1, 0)) begin
                    // ECALL/EBREAK/MRET nhưng rs1 != 0 hoặc rd != 0
                    instruction[31:20] = 12'h000;
                    instruction[19:15] = $urandom_range(31, 1);
                end else begin
                    // imm12 không phải 000, 001, 302 (ví dụ WFI 12'h105)
                    instruction[31:20] = 12'h105;
                    instruction[19:15] = 5'd0;
                    instruction[11:7]  = 5'd0;
                end
            end

            ILL_INVALID_CSR: begin
                instruction[6:0]   = 7'(`OPCODE_ENVIRONMENT);
                instruction[14:12] = 3'b100; // funct3 reserved trong Zicsr
            end

            default: instruction[1:0] = 2'b00;
        endcase
    endfunction

`ifdef USE_SV_CONSTRAINTS
    // Block constraint chuẩn SystemVerilog nếu chạy trên license hỗ trợ svverification
    constraint c_legal_encoding {
        target_inst != INST_ILLEGAL;
        instruction[1:0] == 2'b11;

        (target_inst == INST_ADD)  -> (instruction[6:0] == `OPCODE_RTYPE && instruction[14:12] == 3'b000 && instruction[31:25] == 7'b0000000);
        (target_inst == INST_SUB)  -> (instruction[6:0] == `OPCODE_RTYPE && instruction[14:12] == 3'b000 && instruction[31:25] == 7'b0100000);
        (target_inst == INST_SLLI) -> (instruction[6:0] == `OPCODE_ITYPE && instruction[14:12] == 3'b001 && instruction[31:25] == 7'b0000000);
        (target_inst == INST_SRLI) -> (instruction[6:0] == `OPCODE_ITYPE && instruction[14:12] == 3'b101 && instruction[31:25] == 7'b0000000);
        (target_inst == INST_SRAI) -> (instruction[6:0] == `OPCODE_ITYPE && instruction[14:12] == 3'b101 && instruction[31:25] == 7'b0100000);
        (target_inst == INST_ECALL)  -> (instruction == 32'h00000073);
        (target_inst == INST_EBREAK) -> (instruction == 32'h00100073);
        (target_inst == INST_MRET)   -> (instruction == 32'h30200073);
        (target_inst inside {INST_CSRRW, INST_CSRRS, INST_CSRRC, INST_CSRRWI, INST_CSRRSI, INST_CSRRCI}) -> (
            instruction[6:0] == `OPCODE_ENVIRONMENT &&
            instruction[14:12] inside {3'b001, 3'b010, 3'b011, 3'b101, 3'b110, 3'b111} &&
            instruction[31:20] inside {12'h300, 12'h304, 12'h305, 12'h340, 12'h341, 12'h342, 12'h343, 12'h344}
        );
    }
`endif

    virtual function void do_copy(uvm_object rhs);
        decoder_seq_item rhs_;
        if (!$cast(rhs_, rhs))
            `uvm_fatal("DO_COPY", "Cast failed")
        super.do_copy(rhs);
        instruction = rhs_.instruction;
        target_inst = rhs_.target_inst;
        opcode      = rhs_.opcode;
        funct3      = rhs_.funct3;
        funct7      = rhs_.funct7;
        rs1         = rhs_.rs1;
        rs2         = rhs_.rs2;
        rd          = rhs_.rd;
        raw_imm     = rhs_.raw_imm;
    endfunction

    virtual function bit do_compare(uvm_object rhs, uvm_comparer comparer);
        decoder_seq_item rhs_;
        if (!$cast(rhs_, rhs))
            return 0;
        return super.do_compare(rhs, comparer) &&
               (instruction === rhs_.instruction) &&
               (opcode      === rhs_.opcode)      &&
               (funct3      === rhs_.funct3)      &&
               (funct7      === rhs_.funct7)      &&
               (rs1         === rhs_.rs1)         &&
               (rs2         === rhs_.rs2)         &&
               (rd          === rhs_.rd)          &&
               (raw_imm     === rhs_.raw_imm);
    endfunction

    virtual function string convert2string();
        return $sformatf(
            "inst=%08h (%s) opcode=%02h funct3=%01h funct7=%02h rs1=%0d rs2=%0d rd=%0d raw_imm=%05h",
            instruction, decode_inst_enum(instruction).name(),
            opcode, funct3, funct7, rs1, rs2, rd, raw_imm
        );
    endfunction

endclass
