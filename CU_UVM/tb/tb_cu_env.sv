class cu_env extends uvm_env;

    `uvm_component_utils(cu_env)

    cu_agent      agent;
    cu_scoreboard scoreboard;
    cu_coverage   coverage;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agent      = cu_agent::type_id::create("agent", this);
        scoreboard = cu_scoreboard::type_id::create("scoreboard", this);
        coverage   = cu_coverage::type_id::create("coverage", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        agent.monitor.ap.connect(scoreboard.imp);
        agent.monitor.ap.connect(coverage.analysis_export);
    endfunction

endclass
