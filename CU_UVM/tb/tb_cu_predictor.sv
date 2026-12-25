// PREDICTOR: thuần tính toán. Không biết UVM, interface, monitor hay uvm_error.
// Viết theo SPEC / ISA, KHÔNG chép từ RTL.

typedef struct packed {
    logic       write_done;
    logic       trap_done;
    logic       csr_ready;
    logic [6:0] opcode;
    logic [2:0] funct3;
} cu_in_t;

typedef struct packed {
    logic       jump;
    logic       branch;
    logic [1:0] alu_src_A_select;
    logic [2:0] alu_src_B_select;
    logic       csr_write_enable;
    logic       register_file_write;
    logic [2:0] register_file_write_data_select;
    logic       memory_read;
    logic       memory_write;
    logic       pc_stall;
} cu_out_t;

class cu_predictor;

    function cu_out_t predict(cu_in_t in);
        cu_out_t o;

        o = '0;   // mặc định: không làm gì (NONE = 0 cho mọi select)

        // Stall nếu bất kỳ đơn vị nào chưa xong; không phụ thuộc opcode
        o.pc_stall = !(in.write_done && in.trap_done && in.csr_ready);

        case (in.opcode)
            `OPCODE_LUI:    wr_rd(o, `RF_WD_LUI);

            `OPCODE_AUIPC: begin
                alu(o, `ALU_SRC_A_PC, `ALU_SRC_B_IMM);
                wr_rd(o, `RF_WD_ALU);
            end

            `OPCODE_JAL: begin
                o.jump = 1;
                alu(o, `ALU_SRC_A_PC, `ALU_SRC_B_IMM);
                wr_rd(o, `RF_WD_JUMP);
            end

            `OPCODE_JALR: begin
                o.jump = 1;
                alu(o, `ALU_SRC_A_RD1, `ALU_SRC_B_IMM);
                wr_rd(o, `RF_WD_JUMP);
            end

            `OPCODE_BRANCH: begin
                o.branch = 1;
                alu(o, `ALU_SRC_A_RD1, `ALU_SRC_B_RD2);
            end

            `OPCODE_LOAD: begin
                alu(o, `ALU_SRC_A_RD1, `ALU_SRC_B_IMM);
                wr_rd(o, `RF_WD_LOAD);
                o.memory_read = 1;
            end

            `OPCODE_STORE: begin
                alu(o, `ALU_SRC_A_RD1, `ALU_SRC_B_IMM);
                o.memory_write = 1;
            end

            `OPCODE_ITYPE: begin
                // SRLI/SRAI: chỉ lấy shamt vì imm[10] dùng để phân biệt SRA.
                // SLLI: imm[11:5]=0 nên dùng IMM cho kết quả như shamt.
                alu(o, `ALU_SRC_A_RD1,
                    (in.funct3 == `ITYPE_SRXI) ? `ALU_SRC_B_SHAMT : `ALU_SRC_B_IMM);
                wr_rd(o, `RF_WD_ALU);
            end

            `OPCODE_RTYPE: begin
                alu(o, `ALU_SRC_A_RD1, `ALU_SRC_B_RD2);
                wr_rd(o, `RF_WD_ALU);
            end

            `OPCODE_ENVIRONMENT: predict_system(o, in.funct3);

            default: ;   // FENCE và opcode lạ: NOP
        endcase

        return o;
    endfunction

    // SYSTEM theo Zicsr
    local function void predict_system(ref cu_out_t o, input logic [2:0] f3);
        logic [1:0] src_a;
        logic [2:0] src_b;

        case (f3)
            `CSR_CSRRW:  begin src_a = `ALU_SRC_A_RD1; src_b = `ALU_SRC_B_NONE; end
            `CSR_CSRRS,
            `CSR_CSRRC:  begin src_a = `ALU_SRC_A_RD1; src_b = `ALU_SRC_B_CSR;  end
            `CSR_CSRRWI: begin src_a = `ALU_SRC_A_RS1; src_b = `ALU_SRC_B_NONE; end
            `CSR_CSRRSI,
            `CSR_CSRRCI: begin src_a = `ALU_SRC_A_RS1; src_b = `ALU_SRC_B_CSR;  end
            default:     return;  // 000 (ECALL/EBREAK/MRET) và 100 (reserved)
        endcase

        alu(o, src_a, src_b);
        o.csr_write_enable = 1;
        wr_rd(o, `RF_WD_CSR);
    endfunction

    local function void alu(ref cu_out_t o, input logic [1:0] a, input logic [2:0] b);
        o.alu_src_A_select = a;
        o.alu_src_B_select = b;
    endfunction

    local function void wr_rd(ref cu_out_t o, input logic [2:0] sel);
        o.register_file_write             = 1;
        o.register_file_write_data_select = sel;
    endfunction

endclass
