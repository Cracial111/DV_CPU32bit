class decoder_monitor extends uvm_monitor;

    `uvm_component_utils(decoder_monitor)

    virtual decoder_if vif;

    uvm_analysis_port #(decoder_seq_item) ap;

    function new(string name = "decoder_monitor",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        ap = new("ap", this);

        if (!uvm_config_db#(virtual decoder_if)::get(
                this, "", "vif", vif))
            `uvm_fatal("NOVIF", "Monitor cannot get interface")
    endfunction

    task run_phase(uvm_phase phase);
        decoder_seq_item item;

        forever begin
            // mon_cb lấy mẫu giá trị ngay trước posedge (#1step)
            @(vif.mon_cb);

            if (vif.mon_cb.valid === 1'b1) begin
                item = decoder_seq_item::type_id::create("item");

                item.instruction = vif.mon_cb.instruction;
                item.opcode      = vif.mon_cb.opcode;
                item.funct3      = vif.mon_cb.funct3;
                item.funct7      = vif.mon_cb.funct7;
                item.rs1         = vif.mon_cb.rs1;
                item.rs2         = vif.mon_cb.rs2;
                item.rd          = vif.mon_cb.rd;
                item.raw_imm     = vif.mon_cb.raw_imm;

                ap.write(item);
            end
        end
    endtask

endclass
