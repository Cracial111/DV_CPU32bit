class dm_seq_item extends uvm_sequence_item;

    `uvm_object_utils(dm_seq_item)

    dm_in_t  in;
    dm_out_t out;

    function new(string name = "dm_seq_item");
        super.new(name);
    endfunction

    virtual function string convert2string();
        return $sformatf("ce=%b we=%b addr=%08h wd=%08h mask=%04b rom=%08h",
            in.clk_enable, in.write_enable, in.address, in.write_data,
            in.write_mask, in.rom_read_data);
    endfunction

endclass
