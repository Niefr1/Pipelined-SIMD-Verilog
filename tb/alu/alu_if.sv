interface alu_if (input logic clk);
    logic [24:0] instr;
    logic [127:0] rs1_og, rs2_og, rs3_og;
    logic [127:0] rs1_fwd, rs2_fwd, rs3_fwd;
    logic [127:0] rd;
    logic fwd_sel1, fwd_sel2, fwd_sel3;
    logic [127:0] result;
    logic regWrt; // DUT output
    logic valid; // DUT output
endinterface //alu_if 
