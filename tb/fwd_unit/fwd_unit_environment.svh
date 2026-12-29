class fwd_unit_environment extends uvm_env;
    `uvm_component_utils(fwd_unit_environment)

    fwd_unit_agent agt;
    fwd_unit_scoreboard sbd;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agt = fwd_unit_agent::type_id::create("agt", this);
        sbd = fwd_unit_scoreboard::type_id::create("sbd", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        agt.mon.ap.connect(sbd.sb_ap);
    endfunction
endclass