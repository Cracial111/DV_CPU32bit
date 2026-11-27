interface decoder_if(input logic clk, input logic rst_n);

    logic        valid;
    logic [31:0] instruction;

    logic [6:0]  opcode;
    logic [2:0]  funct3;
    logic [6:0]  funct7;
    logic [4:0]  rs1;
    logic [4:0]  rs2;
    logic [4:0]  rd;
    logic [19:0] raw_imm;

    // Clocking block cho driver: lái tín hiệu tại posedge
    clocking drv_cb @(posedge clk);
        default input #1step output #0;
        output valid;
        output instruction;
    endclocking

    // Clocking block cho monitor: lấy mẫu giá trị ngay trước posedge
    clocking mon_cb @(posedge clk);
        default input #1step;
        input valid;
        input instruction;
        input opcode;
        input funct3;
        input funct7;
        input rs1;
        input rs2;
        input rd;
        input raw_imm;
    endclocking

    modport drv_mp (clocking drv_cb, input clk, input rst_n);
    modport mon_mp (clocking mon_cb, input clk, input rst_n);

    // ---------------- SVA: bắt X/Z ----------------
    property p_valid_known;
        @(posedge clk) disable iff (!rst_n)
            !$isunknown(valid);
    endproperty

    property p_instruction_known;
        @(posedge clk) disable iff (!rst_n)
            valid |-> !$isunknown(instruction);
    endproperty

    property p_outputs_known;
        @(posedge clk) disable iff (!rst_n)
            valid |-> !$isunknown({opcode, funct3, funct7, rs1, rs2, rd, raw_imm});
    endproperty

    a_valid_known: assert property (p_valid_known)
        else $error("[decoder_if] valid is X/Z");

    a_instruction_known: assert property (p_instruction_known)
        else $error("[decoder_if] instruction is X/Z while valid=1");

    a_outputs_known: assert property (p_outputs_known)
        else $error("[decoder_if] DUT output contains X/Z while valid=1");

endinterface
