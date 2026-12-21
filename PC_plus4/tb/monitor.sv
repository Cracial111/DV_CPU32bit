// Samples pc and pc_plus_4 every time the driver strobes sample_ev
// (also when the same pc value is applied twice in a row).
class pc_plus4_monitor extends uvm_monitor;

    `uvm_component_utils(pc_plus4_monitor)

    virtual tb_pc_plus4_if vif;

    uvm_analysis_port #(pc_plus4_seq_item) ap;

    function new(string name = "pc_plus4_monitor", uvm_component parent = null);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual tb_pc_plus4_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal("MON", "Virtual interface not found")
        end
    endfunction

    task run_phase(uvm_phase phase);
        pc_plus4_seq_item tr;

        forever begin
            @(vif.sample_ev);
            tr           = pc_plus4_seq_item::type_id::create("tr");
            tr.pc        = vif.pc;
            tr.pc_plus_4 = vif.pc_plus_4;
            ap.write(tr);
        end
    endtask

endclass
