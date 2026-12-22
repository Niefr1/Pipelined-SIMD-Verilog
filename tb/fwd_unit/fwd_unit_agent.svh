class fwd_unit_agent extends uvm_agent;
    `uvm_component_utils(fwd_unit_agent)

    fwd_unit_sequencer sqr; 
    fwd_unit_driver drv;
    fwd_unit_monitor mon;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        sqr = fwd_unit_sequencer::type_id::create("sqr", this);
        drv = fwd_unit_driver::type_id::create("drv", this);
        mon = fwd_unit_monitor::type_id::create("mon", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        drv.seq_item_port.connect(sqr.seq_item_export);
    endfunction
endclass