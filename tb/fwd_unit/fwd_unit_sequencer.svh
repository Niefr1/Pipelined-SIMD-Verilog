class fwd_unit_sequencer extends uvm_sequencer #(fwd_unit_tr);
    `uvm_component_utils(fwd_unit_sequencer)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
endclass