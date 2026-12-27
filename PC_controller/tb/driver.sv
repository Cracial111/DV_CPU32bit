// PCController is purely combinational: no clock.
// Per item: drive all inputs -> wait for the output to settle -> strobe the monitor.
class pc_controller_driver extends uvm_driver #(pc_controller_seq_item);

    `uvm_component_utils(pc_controller_driver)

    virtual tb_pc_controller_if vif;

    function new(string name = "pc_controller_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual tb_pc_controller_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal("DRV", "Virtual interface not found")
        end
    endfunction

    task run_phase(uvm_phase phase);
        pc_controller_seq_item item;

        forever begin
            seq_item_port.get_next_item(item);

            vif.pc_stall               = item.pc_stall;
            vif.trapped                = item.trapped;
            vif.jump                   = item.jump;
            vif.branch_prediction_miss = item.branch_prediction_miss;
            vif.branch_estimation      = item.branch_estimation;
            vif.pc                     = item.pc;
            vif.jump_target            = item.jump_target;
            vif.branch_target          = item.branch_target;
            vif.branch_target_actual   = item.branch_target_actual;
            vif.trap_target            = item.trap_target;

            #1ns;                 // let the combinational output settle
            -> vif.sample_ev;     // tell the monitor: output is valid now
            #1ns;                 // keep inputs stable while monitor/subscribers run

            seq_item_port.item_done();
        end
    endtask

endclass
