class decoder_coverage extends uvm_subscriber #(decoder_seq_item);

    `uvm_component_utils(decoder_coverage)

    // Chỉ số bin opcode
    localparam int OP_LUI = 0,  OP_AUIPC = 1, OP_JAL   = 2, OP_JALR   = 3,
                   OP_BRANCH = 4, OP_LOAD = 5, OP_STORE = 6, OP_ITYPE = 7,
                   OP_RTYPE = 8, OP_FENCE = 9, OP_SYSTEM = 10, OP_ILLEGAL = 11;
    localparam int NUM_OP = 12;

    int imm_class;   // 0: zero, 1: all-ones (theo độ rộng imm), 2: khác

    // Tính sẵn trong write(): opcode hiện tại có dùng field nào
    bit use_rd;
    bit use_rs1;
    bit use_rs2;
    bit use_imm;

    // Bộ đếm số lần trúng từng bin (thay cho covergroup)
    int cp_opcode_hits[];      // 12 bin
    int cp_funct3_hits[];      // 8 bin
    int cp_funct7_hits[];      // 3 bin: zero, alt(0x20), other  (chỉ R-type)
    int cp_rd_hits[];          // 4 bin: x0, 1-15, 16-30, x31
    int cp_rs1_hits[];
    int cp_rs2_hits[];
    int cp_imm_sign_hits[];    // 2 bin: pos, neg
    int cp_imm_class_hits[];   // 3 bin: zero, all_ones, other
    int cx_funct3_hits[];      // opcode x funct3      (12*8)
    int cx_imm_sign_hits[];    // opcode x imm_sign    (12*2)
    int cx_imm_class_hits[];   // opcode x imm_class   (12*3)

    // Bin bị ignore (1 = ignore)
    bit ign_none[];            // rỗng = không ignore
    bit ign_funct3[];          // ignore: lui, auipc, jal
    bit ign_imm_sign[];        // ignore: rtype
    bit ign_imm_class[];       // ignore: rtype

    function new(string name = "decoder_coverage",
                 uvm_component parent = null);
        super.new(name, parent);

        cp_opcode_hits    = new[NUM_OP];
        cp_funct3_hits    = new[8];
        cp_funct7_hits    = new[3];
        cp_rd_hits        = new[4];
        cp_rs1_hits       = new[4];
        cp_rs2_hits       = new[4];
        cp_imm_sign_hits  = new[2];
        cp_imm_class_hits = new[3];
        cx_funct3_hits    = new[NUM_OP*8];
        cx_imm_sign_hits  = new[NUM_OP*2];
        cx_imm_class_hits = new[NUM_OP*3];

        ign_funct3    = new[NUM_OP*8];
        ign_imm_sign  = new[NUM_OP*2];
        ign_imm_class = new[NUM_OP*3];

        foreach (cp_opcode_hits[i])    cp_opcode_hits[i]    = 0;
        foreach (cp_funct3_hits[i])    cp_funct3_hits[i]    = 0;
        foreach (cp_funct7_hits[i])    cp_funct7_hits[i]    = 0;
        foreach (cp_rd_hits[i])        cp_rd_hits[i]        = 0;
        foreach (cp_rs1_hits[i])       cp_rs1_hits[i]       = 0;
        foreach (cp_rs2_hits[i])       cp_rs2_hits[i]       = 0;
        foreach (cp_imm_sign_hits[i])  cp_imm_sign_hits[i]  = 0;
        foreach (cp_imm_class_hits[i]) cp_imm_class_hits[i] = 0;
        foreach (cx_funct3_hits[i])    cx_funct3_hits[i]    = 0;
        foreach (cx_imm_sign_hits[i])  cx_imm_sign_hits[i]  = 0;
        foreach (cx_imm_class_hits[i]) cx_imm_class_hits[i] = 0;

        foreach (ign_funct3[i])    ign_funct3[i]    = 0;
        foreach (ign_imm_sign[i])  ign_imm_sign[i]  = 0;
        foreach (ign_imm_class[i]) ign_imm_class[i] = 0;

        // cx_opcode_funct3: ignore lui, auipc, jal
        for (int f = 0; f < 8; f++) begin
            ign_funct3[OP_LUI   *8 + f] = 1;
            ign_funct3[OP_AUIPC *8 + f] = 1;
            ign_funct3[OP_JAL   *8 + f] = 1;
        end

        // cx_opcode_imm_sign / cx_opcode_imm_class: ignore rtype
        for (int s = 0; s < 2; s++) ign_imm_sign [OP_RTYPE*2 + s] = 1;
        for (int c = 0; c < 3; c++) ign_imm_class[OP_RTYPE*3 + c] = 1;
    endfunction

    // ---------- Hàm phụ: ánh xạ giá trị -> chỉ số bin ----------
    function int opcode_idx(logic [6:0] op);
        case (op)
            `OPCODE_LUI:         return OP_LUI;
            `OPCODE_AUIPC:       return OP_AUIPC;
            `OPCODE_JAL:         return OP_JAL;
            `OPCODE_JALR:        return OP_JALR;
            `OPCODE_BRANCH:      return OP_BRANCH;
            `OPCODE_LOAD:        return OP_LOAD;
            `OPCODE_STORE:       return OP_STORE;
            `OPCODE_ITYPE:       return OP_ITYPE;
            `OPCODE_RTYPE:       return OP_RTYPE;
            `OPCODE_FENCE:       return OP_FENCE;
            `OPCODE_ENVIRONMENT: return OP_SYSTEM;
            default:             return OP_ILLEGAL;
        endcase
    endfunction

    function int reg_bin(logic [4:0] r);
        if (r == 0)       return 0;
        else if (r <= 15) return 1;
        else if (r <= 30) return 2;
        else              return 3;
    endfunction

    // ---------- Được gọi tự động khi monitor gửi item ----------
    function void write(decoder_seq_item t);
        logic [19:0] ones_mask;
        int          oi;
        int          sgn;

        // Item có X/Z: đã được scoreboard/SVA bắt, không đưa vào coverage
        if ($isunknown({t.opcode, t.funct3, t.funct7, t.rs1, t.rs2, t.rd, t.raw_imm}))
            return;

        // Tính sẵn opcode dùng field nào
        use_rd  = 0;
        use_rs1 = 0;
        use_rs2 = 0;
        use_imm = 0;

        case (t.opcode)
            `OPCODE_LUI, `OPCODE_AUIPC, `OPCODE_JAL: begin
                use_rd  = 1;
                use_imm = 1;
            end

            `OPCODE_JALR, `OPCODE_LOAD, `OPCODE_ITYPE,
            `OPCODE_FENCE, `OPCODE_ENVIRONMENT: begin
                use_rd  = 1;
                use_rs1 = 1;
                use_imm = 1;
            end

            `OPCODE_BRANCH, `OPCODE_STORE: begin
                use_rs1 = 1;
                use_rs2 = 1;
                use_imm = 1;
            end

            `OPCODE_RTYPE: begin
                use_rd  = 1;
                use_rs1 = 1;
                use_rs2 = 1;
            end

            default: ;
        endcase

        case (t.opcode)
            `OPCODE_LUI, `OPCODE_AUIPC, `OPCODE_JAL: ones_mask = 20'hFFFFF;
            default:                                  ones_mask = 20'h00FFF;
        endcase

        if      (t.raw_imm === 20'h0)     imm_class = 0;
        else if (t.raw_imm === ones_mask) imm_class = 1;
        else                              imm_class = 2;

        oi  = opcode_idx(t.opcode);
        sgn = t.instruction[31];

        // cp_opcode, cp_funct3, cx_opcode_funct3
        cp_opcode_hits[oi]++;
        cp_funct3_hits[int'(t.funct3)]++;
        cx_funct3_hits[oi*8 + int'(t.funct3)]++;

        // cp_funct7: chỉ R-type
        if (oi == OP_RTYPE) begin
            if      (t.funct7 == 7'h00) cp_funct7_hits[0]++;
            else if (t.funct7 == 7'h20) cp_funct7_hits[1]++;
            else                        cp_funct7_hits[2]++;
        end

        // cp_rd / cp_rs1 / cp_rs2
        if (use_rd)  cp_rd_hits [reg_bin(t.rd )]++;
        if (use_rs1) cp_rs1_hits[reg_bin(t.rs1)]++;
        if (use_rs2) cp_rs2_hits[reg_bin(t.rs2)]++;

        // cp_imm_sign, cp_imm_class và các cross với opcode
        if (use_imm) begin
            cp_imm_sign_hits [sgn]++;
            cp_imm_class_hits[imm_class]++;
            cx_imm_sign_hits [oi*2 + sgn]++;
            cx_imm_class_hits[oi*3 + imm_class]++;
        end
    endfunction

    // ---------- Tính % coverage của 1 coverpoint/cross ----------
    function real calc_cov(string name, int hits[], bit ign[]);
        int  total;
        int  covered;
        real pct;

        total   = 0;
        covered = 0;

        foreach (hits[i]) begin
            if (ign.size() == 0 || !ign[i]) begin
                total++;
                if (hits[i] > 0) covered++;
            end
        end

        pct = (total == 0) ? 100.0 : (100.0 * covered / total);

        `uvm_info("COVERAGE",
            $sformatf("%-20s %3d/%3d bins  (%6.2f%%)", name, covered, total, pct),
            UVM_NONE)

        return pct;
    endfunction

    function void report_phase(uvm_phase phase);
        real sum;

        super.report_phase(phase);

        sum = 0.0;
        sum += calc_cov("cp_opcode",           cp_opcode_hits,    ign_none);
        sum += calc_cov("cp_funct3",           cp_funct3_hits,    ign_none);
        sum += calc_cov("cp_funct7",           cp_funct7_hits,    ign_none);
        sum += calc_cov("cp_rd",               cp_rd_hits,        ign_none);
        sum += calc_cov("cp_rs1",              cp_rs1_hits,       ign_none);
        sum += calc_cov("cp_rs2",              cp_rs2_hits,       ign_none);
        sum += calc_cov("cp_imm_sign",         cp_imm_sign_hits,  ign_none);
        sum += calc_cov("cp_imm_class",        cp_imm_class_hits, ign_none);
        sum += calc_cov("cx_opcode_funct3",    cx_funct3_hits,    ign_funct3);
        sum += calc_cov("cx_opcode_imm_sign",  cx_imm_sign_hits,  ign_imm_sign);
        sum += calc_cov("cx_opcode_imm_class", cx_imm_class_hits, ign_imm_class);

        `uvm_info("COVERAGE",
            $sformatf("Functional coverage = %0.2f%%", sum / 11.0),
            UVM_NONE)
    endfunction

endclass
