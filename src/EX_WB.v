module EX_WB (
    input wire clk,
    input wire regWrt_in,
    input wire [127:0] result_in,
    input wire [4:0] rd_index_in,
    output reg regWrt_out,
    output reg [127:0] result_out,
    output reg [4:0] rd_index_out
);

    always @ (posedge clk) begin
        result_out <= result_in;
        regWrt_out <= regWrt_in;
        rd_index_out <= rd_index_in;
    end

endmodule
