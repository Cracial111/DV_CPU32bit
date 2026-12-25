class be_seq_item extends uvm_sequence_item;

    `uvm_object_utils(be_seq_item)

    be_in_t  in;
    be_out_t out;

    function new(string name = "be_seq_item");
        super.new(name);
    endfunction

    virtual function string convert2string();
        return $sformatf("rd=%b wr=%b funct3=%03b addr=%02b rf_data=%08h dm_data=%08h",
            in.memory_read, in.memory_write, in.funct3, in.addr, in.rf_data, in.dm_data);
    endfunction

endclass
