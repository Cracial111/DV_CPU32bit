class pc_controller_sequencer extends uvm_sequencer #(pc_controller_seq_item);

    `uvm_component_utils(pc_controller_sequencer)

    function new(string name = "pc_controller_sequencer", uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass


class pc_controller_agent extends uvm_agent;

    `uvm_component_utils(pc_controller_agent)

    pc_controller_sequencer sequencer;
    pc_controller_driver    driver;
    pc_controller_monitor   monitor;

    function new(string name = "pc_controller_agent", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        // UVM_PASSIVE (CPU level): no driver; the monitor samples on the clock instead
        uvm_config_db#(bit)::set(this, "monitor", "clocked_sampling", (get_is_active() == UVM_PASSIVE));
        monitor = pc_controller_monitor::type_id::create("monitor", this);
        if (get_is_active() == UVM_ACTIVE) begin
            sequencer = pc_controller_sequencer::type_id::create("sequencer", this);
            driver    = pc_controller_driver::type_id::create("driver", this);
        end
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        if (get_is_active() == UVM_ACTIVE)
            driver.seq_item_port.connect(sequencer.seq_item_export);
    endfunction

endclass
