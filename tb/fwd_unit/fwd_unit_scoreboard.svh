class fwd_unit_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(fwd_unit_scoreboard)
    int n_skip, n_pass, n_fail;

    uvm_analysis_imp#(fwd_unit_tr, fwd_unit_scoreboard) sb_ap;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        sb_ap = new("sb_ap", this);
    endfunction

    function bit predict(fwd_unit_tr tr, output bit [3:0] expected_sel);
        logic [31:0] written = 32'd0;
        if (tr.regWrt) 
            written[tr.wb_rdi] = 1'b1;
        expected_sel = {written[tr.ex_rs1i], written[tr.ex_rs2i], written[tr.ex_rs3i], written[tr.ex_rdi]};
        return 1;
    endfunction

    function void write(fwd_unit_tr tr);
        bit [3:0] exp_sel;
        if (!predict(tr, exp_sel)) begin
            n_skip++;
            return;
        end

        if (exp_sel !== {tr.fwd_sel1, tr.fwd_sel2, tr.fwd_sel3, tr.fwd_sel4} || tr.result !== tr.result_fwd) begin
            n_fail++;
            `uvm_error("MISMATCH", $sformatf("%s\n expected select = %4b", tr.convert2string(), exp_sel))
        end else begin
            n_pass++;
            `uvm_info("MATCH", tr.convert2string(), UVM_HIGH)
        end

    endfunction

    function void report_phase(uvm_phase phase);
        super.report_phase(phase);
        if (n_pass + n_fail == 0)
            `uvm_error("NOCHECK", "scoreboard checked 0 transactions")
        `uvm_info("SCORE", $sformatf("pass = %0d, fail = %0d, skipped(unmodeled) = %0d", n_pass, n_fail, n_skip), UVM_NONE)
    endfunction
endclass