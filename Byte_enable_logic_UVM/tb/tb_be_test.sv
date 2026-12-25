class be_test extends uvm_test;

    `uvm_component_utils(be_test)

    be_env env;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = be_env::type_id::create("env", this);
    endfunction

    virtual function be_base_sequence make_sequence();
        return be_main_sequence::type_id::create("seq");
    endfunction

    task run_phase(uvm_phase phase);
        be_base_sequence seq = make_sequence();
        phase.raise_objection(this);
        phase.phase_done.set_drain_time(this, 20ns);
        seq.start(env.agent.sequencer);
        phase.drop_objection(this);
    endtask

endclass
