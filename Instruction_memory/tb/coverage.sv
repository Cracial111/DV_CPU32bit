class im_coverage extends uvm_subscriber #(im_seq_item);

    `uvm_component_utils(im_coverage)

    // -------------------------------------------------------------------------
    // pc port
    // -------------------------------------------------------------------------
    covergroup cg_pc with function sample (bit [31:0] pc, bit [31:0] instr, bit instr_x);
        option.per_instance = 1;
        option.name         = "cg_pc";

        // word index = pc[31:2]
        cp_pc_region : coverpoint pc[31:2] {
            bins reg_first    = {0};
            bins reg_prog     = {[1:99]};
            bins reg_fill_mid = {[100:1023]};
            bins reg_trap     = {[1024:1042]};
            bins reg_fill_hi  = {[1043:2046]};
            bins reg_last     = {2047};
            bins reg_just_oor = {2048};
            bins reg_oor      = {[2049:65535]};
            bins reg_far      = {[65536:$]};
        }

        cp_pc_align : coverpoint pc[1:0] {
            bins aligned = {2'b00};
            bins lsb_01  = {2'b01};
            bins lsb_10  = {2'b10};
            bins lsb_11  = {2'b11};
        }

        cross_pc_region_align : cross cp_pc_region, cp_pc_align;

        // every word of the ROM read at least once
        cp_pc_word : coverpoint pc[31:2] {
            bins word[2048] = {[0:2047]};
        }

        // look-alike instructions and special words
        cp_pc_special_word : coverpoint pc[31:2] iff (pc[1:0] == 2'b00) {
            bins srli   = {5};
            bins srai   = {6};
            bins add    = {9};
            bins sub    = {10};
            bins srl    = {15};
            bins sra    = {16};
            bins ecall  = {47};
            bins ebreak = {55};
            bins mret   = {1038};
        }

        // instruction formats actually returned
        cp_opcode : coverpoint instr[6:0] iff (!instr_x) {
            bins lui    = {7'b0110111};
            bins auipc  = {7'b0010111};
            bins jal    = {7'b1101111};
            bins jalr   = {7'b1100111};
            bins branch = {7'b1100011};
            bins load   = {7'b0000011};
            bins store  = {7'b0100011};
            bins op_imm = {7'b0010011};
            bins op_reg = {7'b0110011};
            bins system = {7'b1110011};
        }

        cp_instr_known : coverpoint instr_x {
            bins known   = {1'b0};
            bins unknown = {1'b1};      // X returned (read outside the array)
        }
    endgroup

    // -------------------------------------------------------------------------
    // rom port
    // -------------------------------------------------------------------------
    covergroup cg_rom with function sample (bit [31:0] addr, bit [31:0] data, bit data_x);
        option.per_instance = 1;
        option.name         = "cg_rom";

        cp_rom_access : coverpoint (addr[31:16] == 16'h0000) {
            bins access    = {1'b1};
            bins no_access = {1'b0};
        }

        cp_rom_upper : coverpoint addr[31:16] {
            bins upper_zero  = {16'h0000};
            bins upper_one   = {16'h0001};
            bins upper_other = {[16'h0002:16'hFFFE]};
            bins upper_max   = {16'hFFFF};
        }

        cp_rom_region : coverpoint addr[15:2] iff (addr[31:16] == 16'h0000) {
            bins reg_first    = {0};
            bins reg_prog     = {[1:99]};
            bins reg_fill_mid = {[100:1023]};
            bins reg_trap     = {[1024:1042]};
            bins reg_fill_hi  = {[1043:2046]};
            bins reg_last     = {2047};
            bins reg_gap      = {[2048:16383]};
        }

        cp_rom_align : coverpoint addr[1:0] {
            bins aligned = {2'b00};
            bins lsb_01  = {2'b01};
            bins lsb_10  = {2'b10};
            bins lsb_11  = {2'b11};
        }

        cross_rom_region_align : cross cp_rom_region, cp_rom_align;

        cp_rom_word : coverpoint addr[15:2] iff (addr[31:16] == 16'h0000) {
            bins word[2048] = {[0:2047]};
        }

        cp_rom_known : coverpoint data_x {
            bins known   = {1'b0};
            bins unknown = {1'b1};
        }
    endgroup

    // -------------------------------------------------------------------------
    // both ports together
    // -------------------------------------------------------------------------
    covergroup cg_ports with function sample (bit [31:0] pc, bit [31:0] rom_address);
        option.per_instance = 1;
        option.name         = "cg_ports";

        cp_same_word : coverpoint (pc[31:2] == rom_address[31:2]) {
            bins same_word = {1'b1};
            bins diff_word = {1'b0};
        }
    endgroup

    function new(string name = "im_coverage", uvm_component parent = null);
        super.new(name, parent);
        cg_pc    = new();
        cg_rom   = new();
        cg_ports = new();
    endfunction

    function void write(im_seq_item t);
        bit pc_x;
        bit rom_x;

        pc_x  = $isunknown(t.instruction);
        rom_x = $isunknown(t.rom_read_data);

        cg_pc.sample   (t.pc,          pc_x  ? 32'h0 : t.instruction,   pc_x);
        cg_rom.sample  (t.rom_address, rom_x ? 32'h0 : t.rom_read_data, rom_x);
        cg_ports.sample(t.pc, t.rom_address);
    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        `uvm_info("COV", $sformatf("Functional coverage | cg_pc=%0.2f%% | cg_rom=%0.2f%% | cg_ports=%0.2f%%",
                                   cg_pc.get_inst_coverage(),
                                   cg_rom.get_inst_coverage(),
                                   cg_ports.get_inst_coverage()), UVM_NONE)
    endfunction

endclass
