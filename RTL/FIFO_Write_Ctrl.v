module FIFO_WRITE_CTRL #(
    parameter PTR_WIDTH = 4
)(
    input w_clk,
    input w_rstn,
    input w_inc,
    input [PTR_WIDTH-1:0] r_ptr_sync,
    output [PTR_WIDTH-2:0] w_addr,
    output reg [PTR_WIDTH-1:0] w_ptr_gray,
    output w_full
);

    reg [PTR_WIDTH-1:0] w_ptr;
    wire [PTR_WIDTH-1:0] w_ptr_next;
    wire [PTR_WIDTH-1:0] w_ptr_bin2gray = w_ptr ^ (w_ptr >> 1);

    assign w_ptr_next = w_ptr + (w_inc && !w_full);

    always@(posedge w_clk, negedge w_rstn) begin
        if(~w_rstn) begin
            w_ptr <= 0;
            w_ptr_gray <= 0;
        end else begin
            w_ptr <= w_ptr_next;
            w_ptr_gray <= w_ptr_next ^ (w_ptr_next >> 1);
        end
    end

    assign w_addr = w_ptr[PTR_WIDTH-2:0];
    assign w_full = (w_ptr_gray[PTR_WIDTH-1] != r_ptr_sync[PTR_WIDTH-1]) && 
                    (w_ptr_gray[PTR_WIDTH-2] != r_ptr_sync[PTR_WIDTH-2]) && 
                    (w_ptr_gray[PTR_WIDTH-3:0] == r_ptr_sync[PTR_WIDTH-3:0]);

endmodule