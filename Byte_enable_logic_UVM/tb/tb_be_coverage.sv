class be_coverage extends uvm_subscriber #(be_seq_item);

    `uvm_component_utils(be_coverage)

    // mode: 0 idle, 1 read, 2 write
    // load_ok: là LB/LBU/LH/LHU và căn chỉnh đúng (mới có sign-extend để kiểm)
    // sel_msb: MSB của byte/halfword được chọn
    covergroup cg with function sample(bit [1:0] mode, logic [2:0] funct3,
                                       logic [1:0] addr, bit load_ok, bit sel_msb);
        option.per_instance = 1;
        option.name         = "be_cg";

        cp_mode: coverpoint mode {
            bins idle  = {0};
            bins read  = {1};
            bins write = {2};
        }
        cp_funct3: coverpoint funct3 { bins f[] = {[0:7]}; }
        cp_addr:   coverpoint addr   { bins a[] = {[0:3]}; }

        // 3 x 8 x 4 = 96 tổ hợp điều khiển
        cx_ctrl: cross cp_mode, cp_funct3, cp_addr;

        // LOAD: loại lệnh x MSB 0/1 (kiểm sign vs zero extend)
        cp_load_kind: coverpoint funct3 iff (load_ok) {
            bins lb = {`LOAD_LB};  bins lh = {`LOAD_LH};
            bins lbu = {`LOAD_LBU}; bins lhu = {`LOAD_LHU};
        }
        cp_sel_msb: coverpoint sel_msb iff (load_ok) { bins zero = {0}; bins one = {1}; }
        cx_load_sign: cross cp_load_kind, cp_sel_msb;

        // STORE: loại lệnh x address[1:0] (gồm cả store lệch và reserved)
        cp_store_kind: coverpoint funct3 iff (mode == 2) {
            bins sb = {`STORE_SB};  bins sh = {`STORE_SH};  bins sw = {`STORE_SW};
            bins reserved = {[3:7]};
        }
        cp_store_addr: coverpoint addr iff (mode == 2) { bins a[] = {[0:3]}; }
        cx_store: cross cp_store_kind, cp_store_addr;
    endgroup

    function new(string name, uvm_component parent);
        super.new(name, parent);
        cg = new();
    endfunction

    function void write(be_seq_item t);
        be_in_t i = t.in;
        bit [1:0] mode = i.memory_read ? 2'd1 : (i.memory_write ? 2'd2 : 2'd0);
        bit is_byte = (i.funct3 == `LOAD_LB) || (i.funct3 == `LOAD_LBU);
        bit is_half = (i.funct3 == `LOAD_LH) || (i.funct3 == `LOAD_LHU);
        bit load_ok = i.memory_read && (is_byte || (is_half && !i.addr[0]));
        bit msb     = is_byte ? i.dm_data[8*i.addr + 7] : i.dm_data[16*i.addr[1] + 15];

        cg.sample(mode, i.funct3, i.addr, load_ok, msb);
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("COVERAGE", $sformatf(
            "\n  cx_ctrl=%0.1f%% cx_load_sign=%0.1f%% cx_store=%0.1f%%\n  TOTAL covergroup = %0.2f%%",
            cg.cx_ctrl.get_inst_coverage(), cg.cx_load_sign.get_inst_coverage(),
            cg.cx_store.get_inst_coverage(), cg.get_inst_coverage()), UVM_NONE)
    endfunction

endclass