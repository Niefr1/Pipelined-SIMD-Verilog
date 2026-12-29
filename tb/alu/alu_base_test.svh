class alu_base_test extends uvm_test;
    `uvm_component_utils(alu_base_test)

    alu_environment env;
    // Multiple sequences
    alu_sequence_li seq_li;
    alu_sequence_R3 seq_R3;
    alu_sequence_R4 seq_R4;
    alu_sequence_AHS_MAX seq_AHS_MAX;
    alu_sequence_AHS_MIN seq_AHS_MIN;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = alu_environment::type_id::create("env", this);
        seq_li = alu_sequence_li::type_id::create("seq_li", this);
        seq_R3 = alu_sequence_R3::type_id::create("seq_R3", this);
        seq_R4 = alu_sequence_R4::type_id::create("seq_R4", this);
        seq_AHS_MAX = alu_sequence_AHS_MAX::type_id::create("seq_AHS_MAX", this);
        seq_AHS_MIN = alu_sequence_AHS_MIN::type_id::create("seq_AHS_MIN", this);
    endfunction

    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        seq_li.start(env.agt.sqr);
        seq_R3.start(env.agt.sqr);
        seq_R4.start(env.agt.sqr);
        seq_AHS_MAX.start(env.agt.sqr);
        seq_AHS_MIN.start(env.agt.sqr);
        #20;
        phase.drop_objection(this);
    endtask
endclass