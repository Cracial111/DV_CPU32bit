// Drives one item per clock cycle.
// Inputs change 1 ns AFTER the posedge (like a real flop clk-to-q), so the DUT
// samples them at the NEXT posedge and there is never a race with the clock edge.
class pc_counter_driver extends uvm_driver #(pc_counter_seq_item);

    `uvm_component_utils(pc_counter_driver)

    virtual tb_pc_counter_if vif;

    function new(string name = "pc_counter_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual tb_pc_counter_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal("DRV", "Virtual interface not found")
        end
    endfunction

    task run_phase(uvm_phase phase);
        pc_counter_seq_item item;

        forever begin
            seq_item_port.get_next_item(item);
            drive_item(item);
            seq_item_port.item_done();
        end
    endtask

    task drive_item(pc_counter_seq_item item);
        @(posedge vif.clk);
        #1ns;

        vif.next_pc = item.next_pc;

        if (item.glitch) begin
            // short reset pulse in the middle of the cycle (async reset check)
            vif.reset = 1'b0;
            #(item.glitch_delay * 1ns);
            vif.reset = 1'b1;
            #(item.glitch_width * 1ns);
            vif.reset = 1'b0;
        end
        else begin
            vif.reset = item.reset;
        end
    endtask

endclass
