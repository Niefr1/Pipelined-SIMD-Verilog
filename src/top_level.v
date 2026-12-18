`default_nettype none

module top_level (
    input wire clk,
    input wire reset
);
    // IF
    wire [24:0] IF_instr;

    // ID
    wire [24:0] ID_instr;
    wire [4:0] ID_rs1i;
    wire [4:0] ID_rs2i;
    wire [4:0] ID_rs3i;
    wire [4:0] ID_rdi;
    wire [127:0] ID_rd;
    wire [127:0] ID_rs1;
    wire [127:0] ID_rs2;
    wire [127:0] ID_rs3;

    // EX
    wire [24:0] EX_instr;
    wire [4:0] EX_rdi;
    wire [4:0] EX_rs1i;
    wire [4:0] EX_rs2i;
    wire [4:0] EX_rs3i;
    wire [127:0] EX_rd;
    wire [127:0] EX_rs1;
    wire [127:0] EX_rs2;
    wire [127:0] EX_rs3;
    // forwarding unit outputs (its WB inputs are WB_result/rdi/regWrt)
    wire EX_fwd_sel1;
    wire EX_fwd_sel2;
    wire EX_fwd_sel3;
    wire EX_fwd_sel4;
    wire [127:0] EX_result_fwd;
    // ALU outputs
    wire [127:0] EX_result;
    wire EX_regWrt;

    // WB
    wire [4:0] WB_rdi;
    wire [127:0] WB_result;
    wire WB_regWrt;
    

    // source register indices come straight from the instruction fields
    assign ID_rs1i = ID_instr[9:5];
    assign ID_rs2i = ID_instr[14:10];
    assign ID_rs3i = ID_instr[19:15];

    // IF
    instr_buffer instr_buffer_inst (
        .clk  (clk),
        .reset(reset),
        .out  (IF_instr)
    );

    IF_ID IF_ID_reg_inst (
        .clk      (clk),
        .instr_in (IF_instr),
        .instr_out(ID_instr)
    );

    // ID
    register_file register_file_inst (
        .instr_in   (ID_instr),
        .regWrt     (WB_regWrt),
        .rd_index_WB(WB_rdi),
        .clk        (clk),
        .reset      (reset),
        .ALU_result (WB_result),
        .rs1        (ID_rs1),
        .rs2        (ID_rs2),
        .rs3        (ID_rs3),
        .rd         (ID_rd),
        .rd_index_ID(ID_rdi)
    );

    ID_EX ID_EX_reg_inst (
        .clk         (clk),
        .rs1_in      (ID_rs1),
        .rs2_in      (ID_rs2),
        .rs3_in      (ID_rs3),
        .rd_in       (ID_rd),
        .instr_in    (ID_instr),
        .rd_index_in (ID_rdi),
        .rs1i_in     (ID_rs1i),
        .rs2i_in     (ID_rs2i),
        .rs3i_in     (ID_rs3i),
        .rs1_out     (EX_rs1),
        .rs2_out     (EX_rs2),
        .rs3_out     (EX_rs3),
        .instr_out   (EX_instr),
        .rd_out      (EX_rd),
        .rd_index_out(EX_rdi),
        .rs1i_out    (EX_rs1i),
        .rs2i_out    (EX_rs2i),
        .rs3i_out    (EX_rs3i)
    );

    // EX
    fwd_unit fwd_unit_inst (
        .result    (WB_result),
        .wb_rdi    (WB_rdi),
        .ex_rs1i   (EX_rs1i),
        .ex_rs2i   (EX_rs2i),
        .ex_rs3i   (EX_rs3i),
        .ex_rdi    (EX_rdi),
        .regWrt    (WB_regWrt),
        .fwd_sel1  (EX_fwd_sel1),
        .fwd_sel2  (EX_fwd_sel2),
        .fwd_sel3  (EX_fwd_sel3),
        .fwd_sel4  (EX_fwd_sel4),
        .result_fwd(EX_result_fwd)
    );

    multimedia_alu alu_inst (
        .instr   (EX_instr),
        .rs1_fwd (EX_result_fwd),
        .rs1_og  (EX_rs1),
        .rs2_fwd (EX_result_fwd),
        .rs2_og  (EX_rs2),
        .rs3_fwd (EX_result_fwd),
        .rs3_og  (EX_rs3),
        .rd_fwd  (EX_result_fwd),
        .rd_og   (EX_rd),
        .fwd_sel1(EX_fwd_sel1),
        .fwd_sel2(EX_fwd_sel2),
        .fwd_sel3(EX_fwd_sel3),
        .fwd_sel4(EX_fwd_sel4),
        .result  (EX_result),
        .regWrt  (EX_regWrt)
    );

    EX_WB EX_WB_reg_inst (
        .clk         (clk),
        .regWrt_in   (EX_regWrt),
        .result_in   (EX_result),
        .rd_index_in (EX_rdi),
        .regWrt_out  (WB_regWrt),
        .result_out  (WB_result),
        .rd_index_out(WB_rdi)
    );

endmodule

`default_nettype wire