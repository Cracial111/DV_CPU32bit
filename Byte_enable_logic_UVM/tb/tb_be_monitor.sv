class be_monitor extends uvm_monitor;

    `uvm_component_utils(be_monitor)

    virtual be_if vif;
    uvm_analysis_port #(be_seq_item) ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap = new("ap", this);
        if (!uvm_config_db#(virtual be_if)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "Monitor cannot get interface")
    endfunction

    task run_phase(uvm_phase phase);
        be_seq_item item;

        forever begin
            @(vif.mon_cb);
            if (vif.mon_cb.valid !== 1'b1) continue;

            item = be_seq_item::type_id::create("item");

            item.in.memory_read  = vif.mon_cb.memory_read;
            item.in.memory_write = vif.mon_cb.memory_write;
            item.in.funct3       = vif.mon_cb.funct3;
            item.in.addr         = vif.mon_cb.address;
            item.in.rf_data      = vif.mon_cb.register_file_read_data;
            item.in.dm_data      = vif.mon_cb.data_memory_read_data;

            item.out.rf_wd = vif.mon_cb.register_file_write_data;
            item.out.dm_wd = vif.mon_cb.data_memory_write_data;
            item.out.mask  = vif.mon_cb.write_mask;

            ap.write(item);
        end
    endtask

endclass
