class cu_seq_item extends uvm_sequence_item;

    `uvm_object_utils(cu_seq_item)

    cu_in_t  in;    // sequence điền, driver lái
    cu_out_t out;   // monitor điền (giá trị thật từ DUT)

    function new(string name = "cu_seq_item");
        super.new(name);
    endfunction

    virtual function string convert2string();
        return $sformatf("opcode=%07b funct3=%03b wd/td/cr=%b%b%b",
            in.opcode, in.funct3, in.write_done, in.trap_done, in.csr_ready);
    endfunction

endclass
