module DF_SYNC #(
    parameter WIDTH = 2
)(
    input clk,
    input rstn,
    input [WIDTH-1:0] async_ip,
    output reg [WIDTH-1:0] sync_op
);

    reg [WIDTH-1:0] mid_flop;

    always@(posedge clk, negedge rstn) begin
        if(~rstn) begin
            mid_flop <= 0;
            sync_op <= 0;
        end else begin
            mid_flop <= async_ip;
            sync_op <= mid_flop;
        end
    end

endmodule