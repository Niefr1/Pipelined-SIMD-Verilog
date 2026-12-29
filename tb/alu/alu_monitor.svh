class alu_monitor extends uvm_monitor;
    `uvm_component_utils(alu_monitor)
    virtual alu_if vif;
    uvm_analysis_port#(alu_tr) ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual alu_if)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "alu monitor unable to get virtual interface")
        ap = new("ap", this);
    endfunction

    task run_phase(uvm_phase phase);
        alu_tr tr;
        forever begin
            @ (negedge vif.clk);
            if (vif.valid) begin
                tr = alu_tr::type_id::create("mon_tr", this);
                tr.instr = vif.instr;
                tr.rs1_fwd = vif.rs1_fwd;
                tr.rs1_og = vif.rs1_og;
                tr.rs2_fwd = vif.rs2_fwd;
                tr.rs2_og = vif.rs2_og;
                tr.rs3_fwd = vif.rs3_fwd;
                tr.rs3_og = vif.rs3_og;
                tr.rd_fwd = vif.rd_fwd;
                tr.rd_og = vif.rd_og;
                tr.fwd_sel1 = vif.fwd_sel1;
                tr.fwd_sel2 = vif.fwd_sel2;
                tr.fwd_sel3 = vif.fwd_sel3;
                tr.fwd_sel4 = vif.fwd_sel4;
                tr.result = vif.result;
                tr.regWrt = vif.regWrt;
                ap.write(tr);
            end
        end
    endtask
endclass