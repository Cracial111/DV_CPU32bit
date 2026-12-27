class pc_controller_env extends uvm_env;

    `uvm_component_utils(pc_controller_env)

    pc_controller_agent      agent;
    pc_controller_scoreboard scoreboard;
    pc_controller_coverage   coverage;

    function new(string name = "pc_controller_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agent      = pc_controller_agent::type_id::create("agent", this);
        scoreboard = pc_controller_scoreboard::type_id::create("scoreboard", this);
        coverage   = pc_controller_coverage::type_id::create("coverage", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        agent.monitor.ap.connect(scoreboard.analysis_export);
        agent.monitor.ap.connect(coverage.analysis_export);
    endfunction

endclass
