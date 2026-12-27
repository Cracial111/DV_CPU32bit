class pc_plus4_test extends uvm_test;

    `uvm_component_utils(pc_plus4_test)

    pc_plus4_env env;

    function new(string name = "pc_plus4_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = pc_plus4_env::type_id::create("env", this);
    endfunction

    task run_phase(uvm_phase phase);
        pc_plus4_directed_seq dir_seq;
        pc_plus4_random_seq   rnd_seq;
        int unsigned          num_rand;

        num_rand = 500;
        void'($value$plusargs("NUM_RAND=%d", num_rand));

        phase.raise_objection(this);

        dir_seq = pc_plus4_directed_seq::type_id::create("dir_seq");
        rnd_seq = pc_plus4_random_seq::type_id::create("rnd_seq");
        rnd_seq.num_items = num_rand;

        dir_seq.start(env.agent.sequencer);
        rnd_seq.start(env.agent.sequencer);

        #10ns;      // drain

        phase.drop_objection(this);
    endtask

endclass
