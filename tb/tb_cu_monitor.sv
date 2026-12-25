class cu_monitor extends uvm_monitor;

    `uvm_component_utils(cu_monitor)

    virtual cu_if vif;
    uvm_analysis_port #(cu_seq_item) ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap = new("ap", this);
        if (!uvm_config_db#(virtual cu_if)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "Monitor cannot get interface")
    endfunction

    task run_phase(uvm_phase phase);
        cu_seq_item item;

        forever begin
            @(vif.mon_cb);
            if (vif.mon_cb.valid !== 1'b1) continue;

            item = cu_seq_item::type_id::create("item");   // object MỚI mỗi lần

            item.in.write_done = vif.mon_cb.write_done;
            item.in.trap_done  = vif.mon_cb.trap_done;
            item.in.csr_ready  = vif.mon_cb.csr_ready;
            item.in.opcode     = vif.mon_cb.opcode;
            item.in.funct3     = vif.mon_cb.funct3;

            item.out.jump                = vif.mon_cb.jump;
            item.out.branch              = vif.mon_cb.branch;
            item.out.alu_src_A_select    = vif.mon_cb.alu_src_A_select;
            item.out.alu_src_B_select    = vif.mon_cb.alu_src_B_select;
            item.out.csr_write_enable    = vif.mon_cb.csr_write_enable;
            item.out.register_file_write = vif.mon_cb.register_file_write;
            item.out.register_file_write_data_select =
                                 vif.mon_cb.register_file_write_data_select;
            item.out.memory_read         = vif.mon_cb.memory_read;
            item.out.memory_write        = vif.mon_cb.memory_write;
            item.out.pc_stall            = vif.mon_cb.pc_stall;

            ap.write(item);
        end
    endtask

endclass
