// ============================================================================
// Branch_Logic/branch_env.sv
// ============================================================================
class branch_env extends uvm_env;
  `uvm_component_utils(branch_env)
  branch_agent      agent;
  branch_scoreboard scb;

  function new(string name = "branch_env", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    agent = branch_agent::type_id::create("agent", this);
    scb   = branch_scoreboard::type_id::create("scb", this);
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    agent.mon.ap.connect(scb.item_export);
  endfunction
endclass
