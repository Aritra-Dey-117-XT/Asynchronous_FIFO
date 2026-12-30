module FIFO_MEM_CTRL #(
    parameter ADDR_SIZE = 3,
    parameter DATA_SIZE = 8,
    parameter FIFO_DEPTH = 8
)(
    input w_clk,
    input w_rstn,
    input w_full,
    input w_inc,
    input [ADDR_SIZE-1:0] w_addr,
    input [DATA_SIZE-1:0] w_data,
    input [ADDR_SIZE-1:0] r_addr,
    output [DATA_SIZE-1:0] r_data
);

    integer itr;
    reg [DATA_SIZE-1:0] FIFO_MEM [FIFO_DEPTH-1:0];

    always@(posedge w_clk, negedge w_rstn) begin
        if(~w_rstn) begin
            for(itr = 0; itr < FIFO_DEPTH; itr = itr + 1) begin
                FIFO_MEM[itr] <= {DATA_SIZE{1'b0}};
            end
        end else if(!w_full && w_inc) begin
            FIFO_MEM[w_addr] <= w_data;
        end
    end

    assign r_data = FIFO_MEM[r_addr];

endmodule