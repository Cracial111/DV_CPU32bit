class cu_driver extends uvm_driver #(cu_seq_item);

    `uvm_component_utils(cu_driver)

    virtual cu_if vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual cu_if)::get(this, "", "vif", vif))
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
                vif.drv_cb.opcode     <= req.in.opcode;
                vif.drv_cb.funct3     <= req.in.funct3;
                vif.drv_cb.write_done <= req.in.write_done;
                vif.drv_cb.trap_done  <= req.in.trap_done;
                vif.drv_cb.csr_ready  <= req.in.csr_ready;
                vif.drv_cb.valid      <= 1'b1;
                seq_item_port.item_done();
            end
        end
    endtask

endclass
