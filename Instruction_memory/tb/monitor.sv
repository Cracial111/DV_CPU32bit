// ACTIVE agent  (unit level): samples when the driver strobes sample_ev.
// PASSIVE agent (CPU level) : samples at every clock edge (clocking block, values before the edge).
class im_monitor extends uvm_monitor;

    `uvm_component_utils(im_monitor)

    virtual tb_instruction_memory_if vif;

    uvm_analysis_port #(im_seq_item) ap;

    bit clocked_sampling;

    function new(string name = "im_monitor", uvm_component parent = null);
        super.new(name, parent);
        ap = new("ap", this);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual tb_instruction_memory_if)::get(this, "", "vif", vif)) begin
            `uvm_fatal("MON", "Virtual interface not found")
        end
        if (!uvm_config_db#(bit)::get(this, "", "clocked_sampling", clocked_sampling))
            clocked_sampling = 1'b0;
    endfunction

    task run_phase(uvm_phase phase);
        im_seq_item tr;

        forever begin
            if (clocked_sampling) @(vif.mon_cb);
            else                  @(vif.sample_ev);

            tr = im_seq_item::type_id::create("tr");
            if (clocked_sampling) begin
                tr.pc            = vif.mon_cb.pc;
                tr.rom_address   = vif.mon_cb.rom_address;
                tr.instruction   = vif.mon_cb.instruction;
                tr.rom_read_data = vif.mon_cb.rom_read_data;
            end
            else begin
                tr.pc            = vif.pc;
                tr.rom_address   = vif.rom_address;
                tr.instruction   = vif.instruction;
                tr.rom_read_data = vif.rom_read_data;
            end
            ap.write(tr);
        end
    endtask

endclass
