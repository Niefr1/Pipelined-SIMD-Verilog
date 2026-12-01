module register_file (
    input wire [24:0] instr_in,
    input wire regWrt,
    input wire [4:0] rd_index_WB,
    input wire clk,
    input wire reset,
    input wire [127:0] ALU_result,
    output reg [127:0] rs1,
    output reg [127:0] rs2,
    output reg [127:0] rs3,
    output reg [127:0] rd,
    output wire [4:0] rd_index_ID
);
    reg [127:0] registers [0:31];

    assign rd_index_ID = instr_in[4:0];

    function [127:0] read_reg(input [4:0] idx);
        read_reg = (regWrt && rd_index_WB == idx) ? ALU_result : registers[idx];
    endfunction
    
    always @ (*) begin : Reads
        rs1 = 128'd0;
        rs2 = 128'd0;
        rs3 = 128'd0;
        rd = 128'd0;

        // R4
        if (instr_in[24:23] == 2'b10) begin
            rs1 = read_reg(instr_in[9:5]);
            rs2 = read_reg(instr_in[14:10]); 
            rs3 = read_reg(instr_in[19:15]);
            rd = read_reg(instr_in[4:0]); 
        end

        // R3
        if (instr_in[24:23] == 2'b11) begin
            rs1 = registers[instr_in[9:5]];
            rs2 = registers[instr_in[14:10]];
            rd = registers[instr_in[4:0]];
        end

    end

    always @ (posedge clk) begin : Writes
        if (reset) begin
            for (int i = 0; i < 32; i = i + 1) begin
                registers[i] <= 128'd0;
            end
        end else if (regWrt == 1'b1) begin
            registers[rd_index_WB] <= ALU_result;
        end
    end
endmodule