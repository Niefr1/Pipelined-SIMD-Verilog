module IF_ID (
    input wire clk,
    input wire [24:0] instr_in,
    output reg [24:0] instr_out
);

    always @ (posedge clk) begin
        instr_out <= instr_in;
    end

endmodule
