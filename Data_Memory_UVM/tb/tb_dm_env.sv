class dm_env extends uvm_env;

    `uvm_component_utils(dm_env)

    dm_agent      agent;
    dm_scoreboard scoreboard;
    dm_coverage   coverage;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agent      = dm_agent::type_id::create("agent", this);
        scoreboard = dm_scoreboard::type_id::create("scoreboard", this);
        coverage   = dm_coverage::type_id::create("coverage", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        agent.monitor.ap.connect(scoreboard.imp);
        agent.monitor.ap.connect(coverage.analysis_export);
    endfunction

endclass
