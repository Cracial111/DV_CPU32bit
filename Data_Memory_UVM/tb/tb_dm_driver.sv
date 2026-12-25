class dm_driver extends uvm_driver #(dm_seq_item);

    `uvm_component_utils(dm_driver)

    virtual dm_if vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual dm_if)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "Driver cannot get interface")
    endfunction

    task idle();
        // Với DUT có trạng thái, chu kỳ nghỉ phải KHÔNG ghi: nếu giữ nguyên
        // write_enable cũ thì DUT vẫn ghi ở mọi cạnh clock.
        vif.drv_cb.valid        <= 1'b0;
        vif.drv_cb.clk_enable   <= 1'b0;
        vif.drv_cb.write_enable <= 1'b0;
        vif.drv_cb.address      <= '0;
        vif.drv_cb.write_data   <= '0;
        vif.drv_cb.write_mask   <= '0;
        vif.drv_cb.rom_read_data<= '0;
    endtask

    task run_phase(uvm_phase phase);
        idle();
        wait (vif.rst_n === 1'b1);

        forever begin
            @(vif.drv_cb);
            seq_item_port.try_next_item(req);

            if (req == null) begin
                idle();
            end
            else begin
                vif.drv_cb.clk_enable    <= req.in.clk_enable;
                vif.drv_cb.write_enable  <= req.in.write_enable;
                vif.drv_cb.address       <= req.in.address;
                vif.drv_cb.write_data    <= req.in.write_data;
                vif.drv_cb.write_mask    <= req.in.write_mask;
                vif.drv_cb.rom_read_data <= req.in.rom_read_data;
                vif.drv_cb.valid         <= 1'b1;
                seq_item_port.item_done();
            end
        end
    endtask

endclass
