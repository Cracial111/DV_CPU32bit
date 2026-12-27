class pc_plus4_seq_item extends uvm_sequence_item;

    // ---------------- stimulus ----------------
    rand bit [31:0] pc;

    // ---------------- observation (filled by the monitor) ----------------
    logic [31:0]    pc_plus_4;       // logic: keeps X/Z visible to the scoreboard

    `uvm_object_utils(pc_plus4_seq_item)

    // mix of uniform random values and the areas where pc + 4 is interesting
    constraint c_pc_dist {
        pc dist {
            [32'h0000_0000 : 32'hFFFF_FFFF] :/ 80,
            [32'h7FFF_FFF0 : 32'h7FFF_FFFF] :/ 8,    // crosses the sign boundary
            [32'hFFFF_FFF0 : 32'hFFFF_FFFF] :/ 8,    // wrap-around
            [32'h0000_0000 : 32'h0000_000F] :/ 4
        };
    }

    function new(string name = "pc_plus4_seq_item");
        super.new(name);
    endfunction

    function string convert2string();
        return $sformatf("pc=%08h pc_plus_4=%08h", pc, pc_plus_4);
    endfunction

endclass
