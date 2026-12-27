class im_test extends uvm_test;

    `uvm_component_utils(im_test)

    im_env env;

    function new(string name = "im_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = im_env::type_id::create("env", this);
    endfunction

    task run_phase(uvm_phase phase);
        im_sweep_seq    sweep_seq;
        im_directed_seq dir_seq;
        im_flow_seq     flow_seq;
        im_repeat_seq   rep_seq;
        im_random_seq   rnd_seq;
        int unsigned    num_rand;

        num_rand = 2000;
        void'($value$plusargs("NUM_RAND=%d", num_rand));

        phase.raise_objection(this);

        sweep_seq = im_sweep_seq::type_id::create("sweep_seq");
        dir_seq   = im_directed_seq::type_id::create("dir_seq");
        flow_seq  = im_flow_seq::type_id::create("flow_seq");
        rep_seq   = im_repeat_seq::type_id::create("rep_seq");
        rnd_seq   = im_random_seq::type_id::create("rnd_seq");
        rnd_seq.num_items = num_rand;

        sweep_seq.start(env.agent.sequencer);
        dir_seq.start(env.agent.sequencer);
        flow_seq.start(env.agent.sequencer);
        rep_seq.start(env.agent.sequencer);
        rnd_seq.start(env.agent.sequencer);

        #10ns;      // drain

        phase.drop_objection(this);
    endtask

endclass
