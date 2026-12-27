// =============================================================================
// GOLDEN model of the InstructionMemory contents (2048 words).
// Independent of the RTL: every word below was encoded from the RV32I instruction
// table (standard opcode/funct3 values), NOT from the project's .vh headers.
// Words that are not listed hold the filler  ADDI x0, x0, 0x2BC  = 32'h2BC00013.
// =============================================================================
localparam int unsigned IM_DEPTH = 2048;

function automatic bit [31:0] im_golden_word(int unsigned idx);
    case (idx)
        0: return 32'h2BC00093;   // ADDI
        1: return 32'h01809113;   // SLLI
        2: return 32'h00012193;   // SLTI
        3: return 32'h00013213;   // SLTIU
        4: return 32'h6530C293;   // XORI
        5: return 32'h00415313;   // SRLI
        6: return 32'h40415393;   // SRAI
        7: return 32'h0BC16413;   // ORI
        8: return 32'h0EC2F493;   // ANDI
        9: return 32'h00908533;   // ADD
        10: return 32'h405305B3;   // SUB
        11: return 32'h00339633;   // SLL
        12: return 32'h0020A6B3;   // SLT
        13: return 32'h0020B733;   // SLTU
        14: return 32'h008647B3;   // XOR
        15: return 32'h00365833;   // SRL
        16: return 32'h403658B3;   // SRA
        17: return 32'h0075E933;   // OR
        18: return 32'h00B3F9B3;   // AND
        19: return 32'h00B0A223;   // SW
        20: return 32'h00A093A3;   // SH
        21: return 32'h00F08223;   // SB
        22: return 32'h10000FB7;   // LUI
        23: return 32'h01F0E0B3;   // OR
        24: return 32'h0050AA03;   // LW
        25: return 32'h00409A83;   // LH
        26: return 32'h00408B03;   // LB
        27: return 32'h0040DB83;   // LHU
        28: return 32'h0040CC03;   // LBU
        29: return 32'h2BC00093;   // ADDI
        30: return 32'h00001CB7;   // LUI
        31: return 32'h00001D17;   // AUIPC
        32: return 32'h01E00DEF;   // JAL
        33: return 32'h00208463;   // BEQ
        34: return 32'h00D01463;   // BNE
        35: return 32'h0020C463;   // BLT
        36: return 32'h00115463;   // BGE
        37: return 32'h00116463;   // BLTU
        38: return 32'h00117463;   // BGEU
        39: return 32'h000D8E67;   // JALR
        40: return 32'hF11E1A73;   // CSRRW
        41: return 32'h3410AAF3;   // CSRRS
        42: return 32'h341A3AF3;   // CSRRC
        43: return 32'h3421DB73;   // CSRRWI
        44: return 32'h3053EB73;   // CSRRSI
        45: return 32'h305FFBF3;   // CSRRCI
        46: return 32'h2BC00013;   // ADDI
        47: return 32'h00000073;   // ECALL
        48: return 32'h001D8E67;   // JALR
        49: return 32'h005090A3;   // SH
        50: return 32'h00000B37;   // LUI
        51: return 32'hFBCB0B13;   // ADDI
        52: return 32'hABADCBB7;   // LUI
        53: return 32'hB02B8B93;   // ADDI
        54: return 32'h00C0006F;   // JAL
        55: return 32'h00100073;   // EBREAK
        56: return 32'h2BC00013;   // ADDI
        57: return 32'h10010EB7;   // LUI
        58: return 32'h004E8E13;   // ADDI
        59: return 32'h04100F93;   // ADDI
        60: return 32'h000E2F03;   // LW
        61: return 32'h001F7F13;   // ANDI
        62: return 32'hFE0F1CE3;   // BNE
        63: return 32'h01FE8023;   // SB
        64: return 32'h04200F93;   // ADDI
        65: return 32'h000E2F03;   // LW
        66: return 32'h001F7F13;   // ANDI
        67: return 32'hFE0F1CE3;   // BNE
        68: return 32'h01FE8023;   // SB
        69: return 32'h04100F93;   // ADDI
        70: return 32'h000E2F03;   // LW
        71: return 32'h001F7F13;   // ANDI
        72: return 32'hFE0F1CE3;   // BNE
        73: return 32'h01FE8023;   // SB
        74: return 32'h04400F93;   // ADDI
        75: return 32'h000E2F03;   // LW
        76: return 32'h001F7F13;   // ANDI
        77: return 32'hFE0F1CE3;   // BNE
        78: return 32'h01FE8023;   // SB
        79: return 32'h04200F93;   // ADDI
        80: return 32'h000E2F03;   // LW
        81: return 32'h001F7F13;   // ANDI
        82: return 32'hFE0F1CE3;   // BNE
        83: return 32'h01FE8023;   // SB
        84: return 32'h04500F93;   // ADDI
        85: return 32'h000E2F03;   // LW
        86: return 32'h001F7F13;   // ANDI
        87: return 32'hFE0F1CE3;   // BNE
        88: return 32'h01FE8023;   // SB
        89: return 32'h04200F93;   // ADDI
        90: return 32'h000E2F03;   // LW
        91: return 32'h001F7F13;   // ANDI
        92: return 32'hFE0F1CE3;   // BNE
        93: return 32'h01FE8023;   // SB
        94: return 32'h04500F93;   // ADDI
        95: return 32'h000E2F03;   // LW
        96: return 32'h001F7F13;   // ANDI
        97: return 32'hFE0F1CE3;   // BNE
        98: return 32'h01FE8023;   // SB
        99: return 32'hF51FF06F;   // JAL
        1024: return 32'h34202373;   // CSRRS
        1025: return 32'h00B00393;   // ADDI
        1026: return 32'h00200413;   // ADDI
        1027: return 32'h00400493;   // ADDI
        1028: return 32'h00600513;   // ADDI
        1029: return 32'h00730C63;   // BEQ
        1030: return 32'h00030E63;   // BEQ
        1031: return 32'h00A30C63;   // BEQ
        1032: return 32'h00930A63;   // BEQ
        1033: return 32'h00830863;   // BEQ
        1034: return 32'h0100006F;   // JAL
        1035: return 32'h00000093;   // ADDI
        1036: return 32'h0080006F;   // JAL
        1037: return 32'h0FF10F13;   // ADDI
        1038: return 32'h30200073;   // MRET (privileged-spec encoding)
        1039: return 32'h2BC00013;   // ADDI
        1040: return 32'h2BC00013;   // ADDI
        1041: return 32'h2BC00013;   // ADDI
        1042: return 32'h2BC00013;   // ADDI
        default: return 32'h2BC00013;   // filler: ADDI x0, x0, 0x2BC
    endcase
endfunction
