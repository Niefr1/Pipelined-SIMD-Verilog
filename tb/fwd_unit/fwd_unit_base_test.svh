class fwd_unit_base_test extends uvm_test;
    `uvm_component_utils(fwd_unit_base_test)

    fwd_unit_environment env;
    fwd_unit_sequence seq;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = fwd_unit_environment::type_id::create("env", this);
        seq = fwd_unit_sequence::type_id::create("seq", this);
    endfunction

    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        seq.start(env.agt.sqr);
        #20;
        phase.drop_objection(this);
    endtask
endclass