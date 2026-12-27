class pc_controller_test extends uvm_test;

    `uvm_component_utils(pc_controller_test)

    pc_controller_env env;

    function new(string name = "pc_controller_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = pc_controller_env::type_id::create("env", this);
    endfunction

    task run_phase(uvm_phase phase);
        pc_controller_ctrl_seq   ctrl_seq;
        pc_controller_walk_seq   walk_seq;
        pc_controller_random_seq rnd_seq;
        int unsigned             num_rand;

        num_rand = 1000;
        void'($value$plusargs("NUM_RAND=%d", num_rand));

        phase.raise_objection(this);

        ctrl_seq = pc_controller_ctrl_seq::type_id::create("ctrl_seq");
        walk_seq = pc_controller_walk_seq::type_id::create("walk_seq");
        rnd_seq  = pc_controller_random_seq::type_id::create("rnd_seq");
        rnd_seq.num_items = num_rand;

        ctrl_seq.start(env.agent.sequencer);
        walk_seq.start(env.agent.sequencer);
        rnd_seq.start(env.agent.sequencer);

        #10ns;      // drain

        phase.drop_objection(this);
    endtask

endclass
