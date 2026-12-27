// Reference model (predictor) of PCPlus4: pc + 4, 32-bit wrap-around.
class pc_plus4_predictor extends uvm_object;

    `uvm_object_utils(pc_plus4_predictor)

    function new(string name = "pc_plus4_predictor");
        super.new(name);
    endfunction

    function bit [31:0] predict(bit [31:0] pc);
        return pc + 32'd4;
    endfunction

endclass
