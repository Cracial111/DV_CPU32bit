// Samples all inputs and next_pc every time the driver strobes sample_ev.
class pc_controller_monitor extends uvm_monitor;

    `uvm_component_utils(pc_controller_monitor)

    virtual tb_pc_controller_if vif;

    uvm_analysis_port #(pc_controller_seq_item) ap;

    function new(string name = "pc_controller_monitor", uvm_component parent = null);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual tb_pc_controller_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal("MON", "Virtual interface not found")
        end
    endfunction

    task run_phase(uvm_phase phase);
        pc_controller_seq_item tr;

        forever begin
            @(vif.sample_ev);
            tr = pc_controller_seq_item::type_id::create("tr");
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
            ap.write(tr);
        end
    endtask

endclass
