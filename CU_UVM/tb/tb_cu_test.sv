class cu_test extends uvm_test;

    `uvm_component_utils(cu_test)

    cu_env env;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = cu_env::type_id::create("env", this);
    endfunction

    // Test con chỉ cần override hàm này
    virtual function cu_base_sequence make_sequence();
        return cu_main_sequence::type_id::create("seq");
    endfunction

    task run_phase(uvm_phase phase);
        cu_base_sequence seq = make_sequence();

        phase.raise_objection(this);
        phase.phase_done.set_drain_time(this, 20ns);
        seq.start(env.agent.sequencer);
        phase.drop_objection(this);
    endtask

endclass

class cu_reserved_test extends cu_test;

    `uvm_component_utils(cu_reserved_test)

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    virtual function cu_base_sequence make_sequence();
        return cu_reserved_sequence::type_id::create("seq");
    endfunction

endclass
