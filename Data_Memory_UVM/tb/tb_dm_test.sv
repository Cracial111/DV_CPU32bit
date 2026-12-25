class dm_test extends uvm_test;

    `uvm_component_utils(dm_test)

    dm_env env;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = dm_env::type_id::create("env", this);
    endfunction

    virtual function dm_base_sequence make_sequence();
        return dm_main_sequence::type_id::create("seq");
    endfunction

    task run_phase(uvm_phase phase);
        dm_base_sequence seq = make_sequence();
        phase.raise_objection(this);
        phase.phase_done.set_drain_time(this, 30ns);
        seq.start(env.agent.sequencer);
        phase.drop_objection(this);
    endtask

endclass

class dm_alias_test extends dm_test;

    `uvm_component_utils(dm_alias_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function dm_base_sequence make_sequence();
        return dm_alias_sequence::type_id::create("seq");
    endfunction

endclass
