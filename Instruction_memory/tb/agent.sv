class im_sequencer extends uvm_sequencer #(im_seq_item);

    `uvm_component_utils(im_sequencer)

    function new(string name = "im_sequencer", uvm_component parent = null);
        super.new(name, parent);
    endfunction

endclass


class im_agent extends uvm_agent;

    `uvm_component_utils(im_agent)

    im_sequencer sequencer;
    im_driver    driver;
    im_monitor   monitor;

    function new(string name = "im_agent", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        sequencer = im_sequencer::type_id::create("sequencer", this);
        driver    = im_driver::type_id::create("driver", this);
        monitor   = im_monitor::type_id::create("monitor", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        driver.seq_item_port.connect(sequencer.seq_item_export);
    endfunction

endclass
