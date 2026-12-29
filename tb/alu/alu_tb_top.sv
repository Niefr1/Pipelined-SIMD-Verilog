module alu_tb_top;
    import uvm_pkg::*;
    import alu_env_pkg::*;
    import simd_isa_pkg::*;
    
    logic clk;
    initial clk = 0;
    always #5 clk = ~clk;

    alu_if vif (clk);
    multimedia_alu dut0 (
        .instr(vif.instr),
        .rs1_fwd(vif.rs1_fwd),
        .rs2_fwd(vif.rs2_fwd),
        .rs3_fwd(vif.rs3_fwd),
        .rd_fwd(vif.rd_fwd),
        .rs1_og(vif.rs1_og),
        .rs2_og(vif.rs2_og),
        .rs3_og(vif.rs3_og),
        .rd_og(vif.rd_og),
        .fwd_sel1(vif.fwd_sel1),
        .fwd_sel2(vif.fwd_sel2),
        .fwd_sel3(vif.fwd_sel3),
        .fwd_sel4(vif.fwd_sel4),
        .result(vif.result),
        .regWrt(vif.regWrt)
    );

    initial begin
        uvm_config_db#(virtual alu_if)::set(null, "*", "vif", vif);
        run_test("alu_base_test");
    end
endmodule