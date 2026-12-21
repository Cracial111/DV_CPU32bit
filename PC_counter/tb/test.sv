class pc_counter_test extends uvm_test;

    `uvm_component_utils(pc_counter_test)

    pc_counter_env env;

    function new(string name = "pc_counter_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = pc_counter_env::type_id::create("env", this);
    endfunction

    task run_phase(uvm_phase phase);
        pc_counter_reset_seq    rst_seq;
        pc_counter_directed_seq dir_seq;
        pc_counter_random_seq   rnd_seq;
        int unsigned            num_rand;

        num_rand = 500;
        void'($value$plusargs("NUM_RAND=%d", num_rand));   // make sim ... NUM_RAND=2000

        phase.raise_objection(this);

        rst_seq = pc_counter_reset_seq::type_id::create("rst_seq");
        dir_seq = pc_counter_directed_seq::type_id::create("dir_seq");
        rnd_seq = pc_counter_random_seq::type_id::create("rnd_seq");
        rnd_seq.num_items = num_rand;

        rst_seq.start(env.agent.sequencer);
        dir_seq.start(env.agent.sequencer);
        rnd_seq.start(env.agent.sequencer);

        // drain time: the last item is only captured by the DUT / monitor at the NEXT clock edges
        #50ns;

        phase.drop_objection(this);
    endtask

endclass
