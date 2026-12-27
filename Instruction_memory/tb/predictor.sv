// Reference model (predictor) of InstructionMemory.
//   - Unit level : golden ROM contents (golden.sv, independent of the RTL).
//   - CPU level  : the program loaded by the CPU driver (PC -> instruction associative array).
//     Set use_program = 1 and fill program_mem (the CPU driver holds a handle to this object).
typedef enum {IM_CHK_STRICT, IM_CHK_UNSPEC, IM_CHK_UNSPEC_X} im_chk_e;

class im_predictor extends uvm_object;

    `uvm_object_utils(im_predictor)

    bit [31:0] program_mem [bit [31:0]];     // byte address (word aligned) -> instruction
    bit        use_program;

    function new(string name = "im_predictor");
        super.new(name);
        use_program = 1'b0;
    endfunction

    // ---------------------------------------------------------------- pc port
    function void predict_pc(bit [31:0] pc, output logic [31:0] exp_word,
                             output im_chk_e kind, output string cat);
        bit [31:0]   word_addr;
        int unsigned idx;

        word_addr = {pc[31:2], 2'b00};
        idx       = pc[31:2];

        if (use_program) begin
            if (program_mem.exists(word_addr)) begin
                exp_word = program_mem[word_addr];
                if (pc[1:0] == 2'b00) begin kind = IM_CHK_STRICT; cat = "PC_ALIGNED";   end
                else                  begin kind = IM_CHK_UNSPEC; cat = "PC_UNALIGNED"; end
            end
            else begin
                exp_word = 32'hxxxx_xxxx;
                kind     = IM_CHK_UNSPEC_X;
                cat      = "PC_NOT_IN_PROGRAM";
            end
        end
        else if (idx < IM_DEPTH) begin
            exp_word = im_golden_word(idx);
            if (pc[1:0] == 2'b00) begin kind = IM_CHK_STRICT; cat = "PC_ALIGNED";   end
            else                  begin kind = IM_CHK_UNSPEC; cat = "PC_UNALIGNED"; end
        end
        else begin
            exp_word = 32'hxxxx_xxxx;          // RTL reads outside the array -> X
            kind     = IM_CHK_UNSPEC_X;
            cat      = "PC_OUT_OF_RANGE";
        end
    endfunction

    // ---------------------------------------------------------------- rom port
    function void predict_rom(bit [31:0] addr, output logic [31:0] exp_word,
                              output im_chk_e kind, output string cat);
        int unsigned idx;
        idx = addr[15:2];

        if (addr[31:16] != 16'h0000) begin
            exp_word = 32'h0;                  // explicit else-branch in the RTL
            kind     = IM_CHK_STRICT;
            cat      = "ROM_NO_ACCESS";
        end
        else if (idx < IM_DEPTH) begin
            exp_word = im_golden_word(idx);
            if (addr[1:0] == 2'b00) begin kind = IM_CHK_STRICT; cat = "ROM_ALIGNED";   end
            else                    begin kind = IM_CHK_UNSPEC; cat = "ROM_UNALIGNED"; end
        end
        else begin
            exp_word = 32'hxxxx_xxxx;
            kind     = IM_CHK_UNSPEC_X;
            cat      = "ROM_GAP";
        end
    endfunction

endclass
