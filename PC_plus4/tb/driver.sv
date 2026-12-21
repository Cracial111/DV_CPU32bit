// PCPlus4 is purely combinational: no clock is needed.
// Per item: drive pc -> wait for the output to settle -> strobe the monitor.
class pc_plus4_driver extends uvm_driver #(pc_plus4_seq_item);

    `uvm_component_utils(pc_plus4_driver)

    virtual tb_pc_plus4_if vif;

    function new(string name = "pc_plus4_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual tb_pc_plus4_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal("DRV", "Virtual interface not found")
        end
    endfunction

    task run_phase(uvm_phase phase);
        pc_plus4_seq_item item;

        forever begin
            seq_item_port.get_next_item(item);

            vif.pc = item.pc;
            #1ns;                 // let the combinational output settle
            -> vif.sample_ev;     // tell the monitor: output is valid now
            #1ns;                 // keep pc stable while the monitor/subscribers run

            seq_item_port.item_done();
        end
    endtask

endclass
