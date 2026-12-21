// ============================================================================
// ALU/alu_test.sv
// ============================================================================
class alu_test extends uvm_test;
  `uvm_component_utils(alu_test)
  alu_env env;

  function new(string name = "alu_test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    uvm_config_db#(uvm_active_passive_enum)::set(this, "env.agent", "is_active", UVM_ACTIVE);
    env = alu_env::type_id::create("env", this);
  endfunction

  task run_phase(uvm_phase phase);
    alu_vplan_seq seq = alu_vplan_seq::type_id::create("seq");
    phase.raise_objection(this);
    seq.start(env.agent.sqr);
    #20;
    phase.drop_objection(this);
  endtask
endclass
