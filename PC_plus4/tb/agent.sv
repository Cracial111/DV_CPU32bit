class pc_plus4_sequencer extends uvm_sequencer #(pc_plus4_seq_item);

    `uvm_component_utils(pc_plus4_sequencer)

    function new(string name = "pc_plus4_sequencer", uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass


class pc_plus4_agent extends uvm_agent;

    `uvm_component_utils(pc_plus4_agent)

    pc_plus4_sequencer sequencer;
    pc_plus4_driver    driver;
    pc_plus4_monitor   monitor;

    function new(string name = "pc_plus4_agent", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        sequencer = pc_plus4_sequencer::type_id::create("sequencer", this);
        driver    = pc_plus4_driver::type_id::create("driver", this);
        monitor   = pc_plus4_monitor::type_id::create("monitor", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        driver.seq_item_port.connect(sequencer.seq_item_export);
    endfunction

endclass
