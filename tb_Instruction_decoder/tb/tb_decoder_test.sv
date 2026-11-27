class decoder_test extends uvm_test;

    `uvm_component_utils(decoder_test)

    decoder_env env;

    function new(string name = "decoder_test",
                 uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);

        env = decoder_env::type_id::create("env", this);
    endfunction

    function void end_of_elaboration_phase(uvm_phase phase);
        super.end_of_elaboration_phase(phase);
        uvm_top.print_topology();
    endfunction

    task run_phase(uvm_phase phase);
        decoder_sequence seq;

        phase.raise_objection(this);

        // Chờ monitor/scoreboard/coverage xử lý transaction cuối
        phase.phase_done.set_drain_time(this, 20ns);

        seq = decoder_sequence::type_id::create("seq");
        seq.start(env.agent.sequencer);

        phase.drop_objection(this);
    endtask

endclass
