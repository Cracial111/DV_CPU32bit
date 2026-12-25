class be_driver extends uvm_driver #(be_seq_item);

    `uvm_component_utils(be_driver)

    virtual be_if vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual be_if)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "Driver cannot get interface")
    endfunction

    task run_phase(uvm_phase phase);
        vif.drv_cb.valid <= 1'b0;
        wait (vif.rst_n === 1'b1);

        forever begin
            @(vif.drv_cb);
            seq_item_port.try_next_item(req);

            if (req == null) begin
                vif.drv_cb.valid <= 1'b0;
            end
            else begin
                vif.drv_cb.memory_read             <= req.in.memory_read;
                vif.drv_cb.memory_write            <= req.in.memory_write;
                vif.drv_cb.funct3                  <= req.in.funct3;
                vif.drv_cb.address                 <= req.in.addr;
                vif.drv_cb.register_file_read_data <= req.in.rf_data;
                vif.drv_cb.data_memory_read_data   <= req.in.dm_data;
                vif.drv_cb.valid                   <= 1'b1;
                seq_item_port.item_done();
            end
        end
    endtask

endclass
