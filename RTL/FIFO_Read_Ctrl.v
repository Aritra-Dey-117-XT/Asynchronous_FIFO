module FIFO_READ_CTRL #(
    parameter PTR_WIDTH = 4
)(
    input r_clk,
    input r_rstn,
    input r_inc,
    input [PTR_WIDTH-1:0] w_ptr_sync,
    output [PTR_WIDTH-2:0] r_addr,
    output reg [PTR_WIDTH-1:0] r_ptr_gray,
    output r_empty
);

    reg [PTR_WIDTH-1:0] r_ptr;
    wire [PTR_WIDTH-1:0] r_ptr_next;

    assign r_ptr_next = r_ptr + (r_inc && !r_empty);
    wire [PTR_WIDTH-1:0] r_ptr_bin2gray = r_ptr ^ (r_ptr >> 1);

    always@(posedge r_clk, negedge r_rstn) begin
        if(~r_rstn) begin
            r_ptr <= 0;
            r_ptr_gray <= 0;
        end else begin
            r_ptr <= r_ptr_next;
            r_ptr_gray <= r_ptr_next ^ (r_ptr_next >> 1);
        end
    end

    assign r_addr = r_ptr[PTR_WIDTH-2:0];
    assign r_empty = (r_ptr_gray == w_ptr_sync);

endmodule