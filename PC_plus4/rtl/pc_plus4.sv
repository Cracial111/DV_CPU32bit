`timescale 1ns/1ps

module PCPlus4 (
    input  [31:0] pc,            // Current PC value
    output reg [31:0] pc_plus_4  // PC + 4
);

    always @(*) begin
        pc_plus_4 = pc + 4;
    end

endmodule
