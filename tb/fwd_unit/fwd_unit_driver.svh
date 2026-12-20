class fwd_unit_driver extends uvm_driver #(fwd_unit_tr);
    `uvm_component_utils(fwd_unit_tr)
    virtual fwd_unit_if vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual fwd_unit_if)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "No virtual interface")
    endfunction

    task run_phase(uvm_phase phase);
        vif.valid <= 0;
        forever begin
            fwd_unit_tr tr;
            seq_item_port.get_next_item(tr);
            @ (posedge vif.clk);
            vif.result <= tr.result;
            vif.wb_rdi <= tr.wb_rdi;
            vif.ex_rs1i <= tr.ex_rs1i;
            vif.ex_rs2i <= tr.ex_rs2i;
            vif.ex_rs3i <= tr.ex_rs3i;
            vif.regWrt <= tr.regWrt;
            vif.fwd_sel1 <= tr.fwd_sel1;
            vif.fwd_sel2 <= tr.fwd_sel2;
            vif.fwd_sel3 <= tr.fwd_sel3;
            vif.result_fwd <= tr.result_fwd;
            vif.valid <= 1;
            seq_item_port.item_done();
        end
    endtask
endclass