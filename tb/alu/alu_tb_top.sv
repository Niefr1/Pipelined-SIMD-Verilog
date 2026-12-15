module alu_tb_top;
    import uvm_pkg::*;
    import alu_env_pkg::*;
    import simd_isa_pkg::*;
    
    logic clk = 0;
    always #5 clk = ~clk;

    alu_if vif (clk);


endmodule