// ACTIVE agent  (unit level): samples when the driver strobes sample_ev.
// PASSIVE agent (CPU level) : samples at every clock edge (clocking block, values before the edge).
// The mode comes from the agent through config_db ("clocked_sampling").
class pc_plus4_monitor extends uvm_monitor;

    `uvm_component_utils(pc_plus4_monitor)

    virtual tb_pc_plus4_if vif;

    uvm_analysis_port #(pc_plus4_seq_item) ap;

    bit clocked_sampling;

    function new(string name = "pc_plus4_monitor", uvm_component parent = null);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual tb_pc_plus4_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal("MON", "Virtual interface not found")
        end
        if (!uvm_config_db#(bit)::get(this, "", "clocked_sampling", clocked_sampling))
            clocked_sampling = 1'b0;
    endfunction

    task run_phase(uvm_phase phase);
        pc_plus4_seq_item tr;

        forever begin
            if (clocked_sampling) @(vif.mon_cb);
            else                  @(vif.sample_ev);

            tr = pc_plus4_seq_item::type_id::create("tr");
            if (clocked_sampling) begin
                tr.pc        = vif.mon_cb.pc;
                tr.pc_plus_4 = vif.mon_cb.pc_plus_4;
            end
            else begin
                tr.pc        = vif.pc;
                tr.pc_plus_4 = vif.pc_plus_4;
            end
            ap.write(tr);
        end
    endtask

endclass
