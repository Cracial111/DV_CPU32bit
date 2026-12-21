// ============================================================================
// ALU/alu_vplan_seq.sv
// ============================================================================
class alu_vplan_seq extends uvm_sequence #(alu_item);
  `uvm_object_utils(alu_vplan_seq)

  typedef struct {
    logic [3:0]  op;
    logic [31:0] a;
    logic [31:0] b;
  } vec_t;

  // 42 vector ke thua tu 14 nhom test trong ALU_tb.v
  vec_t vplan_vecs[42] = '{
    // Test 1: ADD
    '{`ALU_OP_ADD,  32'd0,         32'd0},
    '{`ALU_OP_ADD,  32'd1000,      32'd2000},
    '{`ALU_OP_ADD,  32'd1972,      32'd1121},
    // Test 2: SUB
    '{`ALU_OP_SUB,  32'd30,        32'd30},
    '{`ALU_OP_SUB,  32'd10,        32'd20},
    '{`ALU_OP_SUB,  32'd1972,      32'd1121},
    // Test 3: AND
    '{`ALU_OP_AND,  32'hF0F0_F0F0, 32'h0F0F_0F0F},
    '{`ALU_OP_AND,  32'hFFFF_0000, 32'h0F0F_0F0F},
    '{`ALU_OP_AND,  32'h7777_7777, 32'hEF07_189A},
    // Test 4: OR
    '{`ALU_OP_OR,   32'h0000_0000, 32'h0000_0000},
    '{`ALU_OP_OR,   32'hF0F0_F0F0, 32'h0F0F_0F0F},
    '{`ALU_OP_OR,   32'h7777_7777, 32'hEF07_189A},
    // Test 5: XOR
    '{`ALU_OP_XOR,  32'hFFFF_FFFF, 32'hFFFF_FFFF},
    '{`ALU_OP_XOR,  32'hFFFF_FFFF, 32'h0F0F_0F0F},
    '{`ALU_OP_XOR,  32'h7777_7777, 32'hEF07_189A},
    // Test 6: SLT
    '{`ALU_OP_SLT,  32'd30,        32'd30},
    '{`ALU_OP_SLT,  32'h0000_0000, 32'hF000_0001},
    '{`ALU_OP_SLT,  32'd1121,      32'd1972},
    // Test 7: SLTU
    '{`ALU_OP_SLTU, 32'hF000_0000, 32'hF000_0001},
    '{`ALU_OP_SLTU, 32'd1972,      32'h1121},
    '{`ALU_OP_SLTU, 32'd31011,     32'd31011},
    // Test 8: SLL
    '{`ALU_OP_SLL,  32'h1234_5679, 32'd31},
    '{`ALU_OP_SLL,  32'h0FFF_FFFF, 32'd3},
    '{`ALU_OP_SLL,  32'h0F0F_FF00, 32'd1972},
    // Test 9: SRL
    '{`ALU_OP_SRL,  32'hFDEA_DBEF, 32'd4},
    '{`ALU_OP_SRL,  32'hDEAD_BEEF, 32'd8},
    '{`ALU_OP_SRL,  32'hFFFF_FFFF, 32'd1972},
    // Test 10: SRA
    '{`ALU_OP_SRA,  32'hFDEA_DBEF, 32'd4},
    '{`ALU_OP_SRA,  32'h8000_0000, 32'd1972},
    '{`ALU_OP_SRA,  32'h0000_0000, 32'd31011},
    // Test 11: ABJ
    '{`ALU_OP_ABJ,  32'h0FF0_0FF0, 32'hFFFF_FFFF},
    '{`ALU_OP_ABJ,  32'h7812_AEB5, 32'hFFFF_FFFF},
    '{`ALU_OP_ABJ,  32'hFFFF_FFFF, 32'hFFFF_FFFF},
    // Test 12: BPA
    '{`ALU_OP_BPA,  32'hDEAD_BEEF, 32'hCAFE_BEBE},
    '{`ALU_OP_BPA,  32'd1972,      32'd1121},
    '{`ALU_OP_BPA,  32'd31011,     32'd31011},
    // Test 13: NOP
    '{`ALU_OP_NOP,  32'hDEAD_BEEF, 32'hCAFE_BEBE},
    '{`ALU_OP_NOP,  32'd1972,      32'd1121},
    '{`ALU_OP_NOP,  32'd31011,     32'd31011},
    // 3 vector bo sung cho 100% Functional Coverage
    '{`ALU_OP_BPA,  32'd0,         32'd0},        // Hit <op_bpa, zero_1>
    '{`ALU_OP_SRA,  32'h7FFF_FFFF, 32'h8000_0001},// Hit <op_sra, pos_a, neg_b>
    '{`ALU_OP_SLL,  32'h8000_0001, 32'h8000_0001} // Hit <op_sll, neg_a, neg_b>
  };

  function new(string name = "alu_vplan_seq");
    super.new(name);
  endfunction

  task body();
    foreach (vplan_vecs[i]) begin
      req = alu_item::type_id::create("req");
      start_item(req);
      req.alu_op = vplan_vecs[i].op;
      req.src_A  = vplan_vecs[i].a;
      req.src_B  = vplan_vecs[i].b;
      finish_item(req);
    end

    repeat (1000) begin
      req = alu_item::type_id::create("req");
      start_item(req);
      assert(req.randomize());
      finish_item(req);
    end
  endtask
endclass
