class cu_coverage extends uvm_subscriber #(cu_seq_item);

    `uvm_component_utils(cu_coverage)

    covergroup cg with function sample(logic [6:0] opcode, logic [2:0] funct3,
                                       logic [2:0] ready);   // {write_done, trap_done, csr_ready}
        option.per_instance = 1;
        option.name         = "cu_cg";

        cp_opcode: coverpoint opcode {
            bins lui    = {`OPCODE_LUI};
            bins auipc  = {`OPCODE_AUIPC};
            bins jal    = {`OPCODE_JAL};
            bins jalr   = {`OPCODE_JALR};
            bins branch = {`OPCODE_BRANCH};
            bins load   = {`OPCODE_LOAD};
            bins store  = {`OPCODE_STORE};
            bins itype  = {`OPCODE_ITYPE};
            bins rtype  = {`OPCODE_RTYPE};
            bins fence  = {`OPCODE_FENCE};
            bins system = {`OPCODE_ENVIRONMENT};
            bins illegal = default;
        }

        cp_funct3: coverpoint funct3 { bins f[] = {[0:7]}; }

        cp_ready: coverpoint ready { bins combo[] = {[0:7]}; }

        cp_stall: coverpoint (ready != 3'b111) {
            bins run   = {0};
            bins stall = {1};
        }

        cx_opcode_funct3: cross cp_opcode, cp_funct3 {
            // SYSTEM funct3=100 là encoding reserved, test riêng (cu_reserved_test)
            ignore_bins reserved = binsof(cp_opcode.system) && binsof(cp_funct3) intersect {4};
        }

        cx_opcode_stall: cross cp_opcode, cp_stall;
    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg = new();
    endfunction

    function void write(cu_seq_item t);
        cg.sample(t.in.opcode, t.in.funct3,
                  {t.in.write_done, t.in.trap_done, t.in.csr_ready});
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("COVERAGE", $sformatf(
            "\n  cp_opcode=%0.1f%% cp_funct3=%0.1f%% cp_ready=%0.1f%% cp_stall=%0.1f%%\n  cx_opcode_funct3=%0.1f%% cx_opcode_stall=%0.1f%%\n  TOTAL covergroup = %0.2f%%",
            cg.cp_opcode.get_inst_coverage(), cg.cp_funct3.get_inst_coverage(),
            cg.cp_ready.get_inst_coverage(),  cg.cp_stall.get_inst_coverage(),
            cg.cx_opcode_funct3.get_inst_coverage(),
            cg.cx_opcode_stall.get_inst_coverage(),
            cg.get_inst_coverage()), UVM_NONE)
    endfunction

endclass

