// ============================================================================
// Branch_Logic/branch_cov.sv
// ============================================================================
class branch_cov extends uvm_subscriber #(branch_item);
  `uvm_component_utils(branch_cov)
  branch_item tr;

  covergroup cg_branch;
    cp_branch: coverpoint tr.branch {
      bins b_0 = {1'b0};
      bins b_1 = {1'b1};
    }
    cp_est: coverpoint tr.branch_estimation {
      bins est_0 = {1'b0};
      bins est_1 = {1'b1};
    }
    cp_zero: coverpoint tr.alu_zero {
      bins z_0 = {1'b0};
      bins z_1 = {1'b1};
    }
    cp_funct3: coverpoint tr.funct3 {
      bins f_beq     = {`BRANCH_BEQ};
      bins f_bne     = {`BRANCH_BNE};
      bins f_blt     = {`BRANCH_BLT};
      bins f_bge     = {`BRANCH_BGE};
      bins f_bltu    = {`BRANCH_BLTU};
      bins f_bgeu    = {`BRANCH_BGEU};
      bins f_invalid = {3'b010, 3'b011};
    }
    cp_taken: coverpoint tr.branch_taken {
      bins not_taken = {1'b0};
      bins taken     = {1'b1};
    }
    cp_miss: coverpoint tr.branch_prediction_miss {
      bins hit  = {1'b0};
      bins miss = {1'b1};
    }
    cross_all: cross cp_branch, cp_est, cp_zero, cp_funct3;
  endgroup

  function new(string name = "branch_cov", uvm_component parent = null);
    super.new(name, parent);
    cg_branch = new();
  endfunction

  function void write(branch_item t);
    tr = t;
    cg_branch.sample();
  endfunction
endclass
