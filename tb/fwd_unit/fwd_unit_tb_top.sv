module fwd_unit_tb_top;
    import uvm_pkg::*;
    import fwd_unit_env_pkg::*;
    import simd_isa_pkg::*;

    logic clk;
    initial clk = 0;
    always #5 clk = ~clk;

    fwd_unit_if vif (clk);
    fwd_unit dut0 (
        .result(vif.result),
        .wb_rdi(vif.wb_rdi),
        .ex_rs1i(vif.ex_rs1i),
        .ex_rs2i(vif.ex_rs2i),
        .ex_rs3i(vif.ex_rs3i),
        .ex_rdi(vif.ex_rdi),
        .regWrt(vif.regWrt),
        .fwd_sel1(vif.fwd_sel1),
        .fwd_sel2(vif.fwd_sel2),
        .fwd_sel3(vif.fwd_sel3),
        .fwd_sel4(vif.fwd_sel4),
        .result_fwd(vif.result_fwd)
    );

    initial begin
        uvm_config_db#(virtual fwd_unit_if)::set(null, "*", "vif", vif);
        run_test("fwd_unit_base_test");
    end
endmodule