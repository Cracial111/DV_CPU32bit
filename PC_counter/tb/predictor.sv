// Reference model (predictor) of ProgramCounter: D-FF, async active-high reset.
// Plain object (no clock, no ports): callers pass it values and read the expected result,
// so it can be used by the unit scoreboard AND by a CPU-level prediction model (class handle).
class pc_counter_predictor extends uvm_object;

    `uvm_object_utils(pc_counter_predictor)

    bit [31:0] expected_pc;      // value the register should hold right now
    bit        valid;            // 0 until the model knows the register content

    function new(string name = "pc_counter_predictor");
        super.new(name);
        reset_model();
    endfunction

    function void reset_model();
        expected_pc = 32'h0;
        valid       = 1'b0;
    endfunction

    // one clock edge: reset ? 0 : next_pc   (pass the EXPECTED next_pc at CPU level)
    function void clock_edge(bit reset, bit [31:0] next_pc);
        expected_pc = reset ? 32'h0 : next_pc;
        valid       = 1'b1;
    endfunction

    // reset rose between clock edges: pc is cleared immediately
    function void async_reset();
        expected_pc = 32'h0;
        valid       = 1'b1;
    endfunction

endclass
