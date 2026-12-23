class im_monitor extends uvm_monitor;

    `uvm_component_utils(im_monitor)

    virtual tb_instruction_memory_if vif;

    uvm_analysis_port #(im_seq_item) ap;

    function new(string name = "im_monitor", uvm_component parent = null);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual tb_instruction_memory_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal("MON", "Virtual interface not found")
        end
    endfunction

    task run_phase(uvm_phase phase);
        im_seq_item tr;

        forever begin
            @(vif.sample_ev);
            tr = im_seq_item::type_id::create("tr");
            tr.pc            = vif.pc;
            tr.rom_address   = vif.rom_address;
            tr.instruction   = vif.instruction;
            tr.rom_read_data = vif.rom_read_data;
            ap.write(tr);
        end
    endtask

endclass
