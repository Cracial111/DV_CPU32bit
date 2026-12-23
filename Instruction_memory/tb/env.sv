class im_env extends uvm_env;

    `uvm_component_utils(im_env)

    im_agent      agent;
    im_scoreboard scoreboard;
    im_coverage   coverage;

    function new(string name = "im_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agent      = im_agent::type_id::create("agent", this);
        scoreboard = im_scoreboard::type_id::create("scoreboard", this);
        coverage   = im_coverage::type_id::create("coverage", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        agent.monitor.ap.connect(scoreboard.analysis_export);
        agent.monitor.ap.connect(coverage.analysis_export);
    endfunction

endclass
