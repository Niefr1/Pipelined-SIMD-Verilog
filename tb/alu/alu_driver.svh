class alu_driver extends uvm_driver #(alu_tr);
    `uvm_component_utils(alu_driver)
    virtual alu_if vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual alu_if)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "No virtual interface")
    endfunction

    task run_phase(uvm_phase phase);
        vif.valid <= 0;
        forever begin
            alu_tr tr;
            seq_item_port.get_next_item(tr);
            @ (posedge vif.clk);
            vif.instr <= tr.instr;
            vif.rs1_fwd <= tr.rs1_fwd;
            vif.rs1_og <= tr.rs1_og;
            vif.rs2_fwd <= tr.rs2_fwd;
            vif.rs2_og <= tr.rs2_og;
            vif.rs3_fwd <= tr.rs3_fwd;
            vif.rs3_og <= tr.rs3_og;
            vif.rd_fwd <= tr.rd_fwd;
            vif.rd_og <= tr.rd_og;
            vif.fwd_sel1 <= tr.fwd_sel1;
            vif.fwd_sel2 <= tr.fwd_sel2;
            vif.fwd_sel3 <= tr.fwd_sel3;
            vif.fwd_sel4 <= tr.fwd_sel4;
            vif.valid <= 1;
            seq_item_port.item_done();
        end
    endtask
endclass