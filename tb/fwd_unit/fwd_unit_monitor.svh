class fwd_unit_monitor extends uvm_monitor;
    `uvm_component_utils(fwd_unit_monitor)
    virtual fwd_unit_if vif;
    uvm_analysis_port#(fwd_unit_tr) ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    
    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual fwd_unit_if)::get(this, "", "vif", vif))
            `uvm_fatal("NOVIF", "fwd_unit monitor unable to get virtual interface")
        ap = new("ap", this);
    endfunction

    task run_phase(uvm_phase phase);
        fwd_unit_tr tr;
        forever begin 
            @ (negedge vif.clk)
            if (vif.valid) begin
                tr = fwd_unit_tr::type_id::create("mon_tr", this);
                tr.result = vif.result;
                tr.wb_rdi = vif.wb_rdi;
                tr.ex_rs1i = vif.ex_rs1i;
                tr.ex_rs2i = vif.ex_rs2i;
                tr.ex_rs3i = vif.ex_rs3i;
                tr.ex_rdi = vif.ex_rdi;
                tr.regWrt = vif.regWrt;
                tr.fwd_sel1 = vif.fwd_sel1;
                tr.fwd_sel2 = vif.fwd_sel2;
                tr.fwd_sel3 = vif.fwd_sel3;
                tr.fwd_sel4 = vif.fwd_sel4;
                tr.result_fwd = vif.result_fwd;
                ap.write(tr);
            end
        end
    endtask
endclass