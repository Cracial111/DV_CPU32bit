class dm_monitor extends uvm_monitor;

    `uvm_component_utils(dm_monitor)

    virtual dm_if vif;
    uvm_analysis_port #(dm_seq_item) ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap = new("ap", this);
        if (!uvm_config_db#(virtual dm_if)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "Monitor cannot get interface")
    endfunction

    task run_phase(uvm_phase phase);
        dm_seq_item item;

        forever begin
            @(vif.mon_cb);
            if (vif.mon_cb.valid !== 1'b1) continue;

            item = dm_seq_item::type_id::create("item");

            item.in.clk_enable    = vif.mon_cb.clk_enable;
            item.in.write_enable  = vif.mon_cb.write_enable;
            item.in.address       = vif.mon_cb.address;
            item.in.write_data    = vif.mon_cb.write_data;
            item.in.write_mask    = vif.mon_cb.write_mask;
            item.in.rom_read_data = vif.mon_cb.rom_read_data;

            item.out.rom_address     = vif.mon_cb.rom_address;
            item.out.read_data       = vif.mon_cb.read_data;
            item.out.written_data    = vif.mon_cb.written_data;
            item.out.written_address = vif.mon_cb.written_address;

            ap.write(item);   // theo đúng thứ tự thời gian
        end
    endtask

endclass
