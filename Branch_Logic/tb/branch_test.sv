// ============================================================================
// Branch_Logic/branch_test.sv
// ============================================================================
class branch_test extends uvm_test;
  `uvm_component_utils(branch_test)
  branch_env env;

  function new(string name = "branch_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    uvm_config_db#(uvm_active_passive_enum)::set(this, "env.agent", "is_active", UVM_ACTIVE);
    env = branch_env::type_id::create("env", this);
  endfunction

  task run_phase(uvm_phase phase);
    branch_vplan_seq seq = branch_vplan_seq::type_id::create("seq");
    phase.raise_objection(this);
    seq.start(env.agent.sqr);
    #20;
    phase.drop_objection(this);
  endtask
endclass
