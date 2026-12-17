class alu_environment extends uvm_env;
    `uvm_component_utils(alu_environment)

    alu_agent agt;
    alu_scoreboard sbd;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agt = alu_agent::type_id::create("agt", this);
        sbd = alu_scoreboard::type_id::create("sbd", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        agt.mon.ap.connect(sbd.sb_ap);
    endfunction
endclass