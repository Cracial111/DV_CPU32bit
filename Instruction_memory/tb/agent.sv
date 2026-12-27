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
        // UVM_PASSIVE (CPU level): no driver; the monitor samples on the clock instead
        uvm_config_db#(bit)::set(this, "monitor", "clocked_sampling", (get_is_active() == UVM_PASSIVE));
        monitor = im_monitor::type_id::create("monitor", this);
        if (get_is_active() == UVM_ACTIVE) begin
            sequencer = im_sequencer::type_id::create("sequencer", this);
            driver    = im_driver::type_id::create("driver", this);
        end
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        if (get_is_active() == UVM_ACTIVE)
            driver.seq_item_port.connect(sequencer.seq_item_export);
    endfunction

endclass
