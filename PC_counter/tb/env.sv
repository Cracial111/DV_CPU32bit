class pc_counter_env extends uvm_env;

    `uvm_component_utils(pc_counter_env)

    pc_counter_agent      agent;
    pc_counter_scoreboard scoreboard;
    pc_counter_coverage   coverage;

    function new(string name = "pc_counter_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agent      = pc_counter_agent::type_id::create("agent", this);
        scoreboard = pc_counter_scoreboard::type_id::create("scoreboard", this);
        coverage   = pc_counter_coverage::type_id::create("coverage", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        agent.monitor.ap.connect(scoreboard.analysis_export);
        agent.monitor.ap.connect(coverage.analysis_export);
    endfunction

endclass
