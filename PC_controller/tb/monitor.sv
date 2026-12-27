// ACTIVE agent  (unit level): samples when the driver strobes sample_ev.
// PASSIVE agent (CPU level) : samples at every clock edge (clocking block, values before the edge).
class pc_controller_monitor extends uvm_monitor;

    `uvm_component_utils(pc_controller_monitor)

    virtual tb_pc_controller_if vif;

    uvm_analysis_port #(pc_controller_seq_item) ap;

    bit clocked_sampling;

    function new(string name = "pc_controller_monitor", uvm_component parent = null);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual tb_pc_controller_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal("MON", "Virtual interface not found")
        end
        if (!uvm_config_db#(bit)::get(this, "", "clocked_sampling", clocked_sampling))
            clocked_sampling = 1'b0;
    endfunction

    task run_phase(uvm_phase phase);
        pc_controller_seq_item tr;

        forever begin
            if (clocked_sampling) @(vif.mon_cb);
            else                  @(vif.sample_ev);

            tr = pc_controller_seq_item::type_id::create("tr");
            if (clocked_sampling) begin
                tr.pc_stall               = vif.mon_cb.pc_stall;
                tr.trapped                = vif.mon_cb.trapped;
                tr.jump                   = vif.mon_cb.jump;
                tr.branch_prediction_miss = vif.mon_cb.branch_prediction_miss;
                tr.branch_estimation      = vif.mon_cb.branch_estimation;
                tr.pc                     = vif.mon_cb.pc;
                tr.jump_target            = vif.mon_cb.jump_target;
                tr.branch_target          = vif.mon_cb.branch_target;
                tr.branch_target_actual   = vif.mon_cb.branch_target_actual;
                tr.trap_target            = vif.mon_cb.trap_target;
                tr.next_pc                = vif.mon_cb.next_pc;
            end
            else begin
                tr.pc_stall               = vif.pc_stall;
                tr.trapped                = vif.trapped;
                tr.jump                   = vif.jump;
                tr.branch_prediction_miss = vif.branch_prediction_miss;
                tr.branch_estimation      = vif.branch_estimation;
                tr.pc                     = vif.pc;
                tr.jump_target            = vif.jump_target;
                tr.branch_target          = vif.branch_target;
                tr.branch_target_actual   = vif.branch_target_actual;
                tr.trap_target            = vif.trap_target;
                tr.next_pc                = vif.next_pc;
            end
            ap.write(tr);
        end
    endtask

endclass
