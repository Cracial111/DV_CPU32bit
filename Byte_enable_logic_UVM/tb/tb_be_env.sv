class be_env extends uvm_env;

    `uvm_component_utils(be_env)

    be_agent      agent;
    be_scoreboard scoreboard;
    be_coverage   coverage;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agent      = be_agent::type_id::create("agent", this);
        scoreboard = be_scoreboard::type_id::create("scoreboard", this);
        coverage   = be_coverage::type_id::create("coverage", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        agent.monitor.ap.connect(scoreboard.imp);
        agent.monitor.ap.connect(coverage.analysis_export);
    endfunction

endclass
