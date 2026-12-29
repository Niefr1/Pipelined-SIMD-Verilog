interface fwd_unit_if (input logic clk);
    logic [127:0] result;
    logic [4:0] wb_rdi;
    logic [4:0] ex_rs1i;
    logic [4:0] ex_rs2i;
    logic [4:0] ex_rs3i;
    logic [4:0] ex_rdi;
    logic regWrt;
    logic fwd_sel1;
    logic fwd_sel2;
    logic fwd_sel3;
    logic fwd_sel4;
    logic [127:0] result_fwd;
    logic valid;
endinterface