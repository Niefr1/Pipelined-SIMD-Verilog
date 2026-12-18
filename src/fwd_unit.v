module fwd_unit (
    input wire [127:0] result,
    input wire [4:0] wb_rdi,
    input wire [4:0] ex_rs1i,
    input wire [4:0] ex_rs2i,
    input wire [4:0] ex_rs3i,
    input wire [4:0] ex_rdi,
    input wire regWrt,
    output reg fwd_sel1,
    output reg fwd_sel2,
    output reg fwd_sel3,
    output reg fwd_sel4,
    output wire [127:0] result_fwd
);

    assign result_fwd = result;

    always @ (*) begin
        fwd_sel1 = 0;
        fwd_sel2 = 0;
        fwd_sel3 = 0;
        fwd_sel4 = 0;
        
        if ((wb_rdi == ex_rs1i) && regWrt) fwd_sel1 = 1;
        if ((wb_rdi == ex_rs2i) && regWrt) fwd_sel2 = 1;
        if ((wb_rdi == ex_rs3i) && regWrt) fwd_sel3 = 1;
        if ((wb_rdi == ex_rdi) && regWrt) fwd_sel4 = 1;
    end

endmodule