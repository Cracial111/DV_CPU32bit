class pc_counter_sequencer extends uvm_sequencer #(pc_counter_seq_item);

    `uvm_component_utils(pc_counter_sequencer)

    function new(string name = "pc_counter_sequencer", uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass


class pc_counter_agent extends uvm_agent;

    `uvm_component_utils(pc_counter_agent)

    pc_counter_sequencer sequencer;
    pc_counter_driver    driver;
    pc_counter_monitor   monitor;

    function new(string name = "pc_counter_agent", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        monitor = pc_counter_monitor::type_id::create("monitor", this);
        // UVM_PASSIVE (CPU level): only the monitor exists, nothing drives the DUT
        if (get_is_active() == UVM_ACTIVE) begin
            sequencer = pc_counter_sequencer::type_id::create("sequencer", this);
            driver    = pc_counter_driver::type_id::create("driver", this);
        end
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        if (get_is_active() == UVM_ACTIVE)
            driver.seq_item_port.connect(sequencer.seq_item_export);
    endfunction

endclass
