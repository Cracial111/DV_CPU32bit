class decoder_driver extends uvm_driver #(decoder_seq_item);

    `uvm_component_utils(decoder_driver)

    virtual decoder_if vif;

    function new(string name = "decoder_driver",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        if (!uvm_config_db#(virtual decoder_if)::get(
                this, "", "vif", vif))
            `uvm_fatal("NOVIF", "Driver cannot get interface")
    endfunction

    task run_phase(uvm_phase phase);
        decoder_seq_item item;

        // Giá trị idle trong lúc reset
        vif.drv_cb.valid       <= 1'b0;
        vif.drv_cb.instruction <= '0;
        wait (vif.rst_n === 1'b1);

        forever begin
            @(vif.drv_cb);
            seq_item_port.try_next_item(item);

            if (item == null) begin
                // Không có item: chu kỳ nghỉ
                vif.drv_cb.valid <= 1'b0;
            end
            else begin
                // Có item: lái ngay tại posedge, hỗ trợ back-to-back
                vif.drv_cb.instruction <= item.instruction;
                vif.drv_cb.valid       <= 1'b1;
                seq_item_port.item_done();
            end
        end
    endtask

endclass
