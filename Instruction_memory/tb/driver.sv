// InstructionMemory is purely combinational (no clock).
// Per item: drive pc and rom_address -> wait for the outputs to settle -> strobe the monitor.
class im_driver extends uvm_driver #(im_seq_item);

    `uvm_component_utils(im_driver)

    virtual tb_instruction_memory_if vif;

    function new(string name = "im_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual tb_instruction_memory_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal("DRV", "Virtual interface not found")
        end
    endfunction

    task run_phase(uvm_phase phase);
        im_seq_item item;

        // the ROM is filled by an initial block at time 0: start after that (no race)
        #1ns;

        forever begin
            seq_item_port.get_next_item(item);

            vif.pc          = item.pc;
            vif.rom_address = item.rom_address;

            #1ns;                 // let the combinational outputs settle
            -> vif.sample_ev;     // tell the monitor: outputs are valid now
            #1ns;

            seq_item_port.item_done();
        end
    endtask

endclass
