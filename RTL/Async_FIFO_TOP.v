`include "FIFO_Mem_Ctrl.v"
`include "Double_Flop_Sync.v"
`include "FIFO_Write_Ctrl.v"
`include "FIFO_Read_Ctrl.v"

module ASYNC_FIFO_TOP # (
    parameter ADDR_SIZE = 3,
    parameter DATA_SIZE = 8,
    parameter FIFO_DEPTH = 8,
    parameter PTR_WIDTH = 4
)(
    input w_clk,
    input w_rstn,
    input w_inc,
    input [DATA_SIZE-1:0] w_data,
    input r_clk,
    input r_rstn,
    input r_inc,
    output [DATA_SIZE-1:0] r_data,
    output w_full,
    output r_empty
);

    wire [ADDR_SIZE-1:0] w_addr, r_addr;
    wire [PTR_WIDTH-1:0] w_ptr_gray, r_ptr_gray;
    wire [PTR_WIDTH-1:0] r2w_ptr, w2r_ptr;

    FIFO_MEM_CTRL #(
        .ADDR_SIZE(ADDR_SIZE), 
        .DATA_SIZE(DATA_SIZE), 
        .FIFO_DEPTH(FIFO_DEPTH)
    ) fifo_mem_unit (
        .w_clk(w_clk),
        .w_rstn(w_rstn),
        .w_full(w_full),
        .w_inc(w_inc),
        .w_addr(w_addr),
        .w_data(w_data),
        .r_addr(r_addr),
        .r_data(r_data)
    );


    DF_SYNC #(.WIDTH(PTR_WIDTH)) r2w_sync_unit (
        .clk(w_clk),
        .rstn(w_rstn),
        .async_ip(r_ptr_gray),
        .sync_op(r2w_ptr)
    );

    FIFO_WRITE_CTRL #(.PTR_WIDTH(PTR_WIDTH)) fifo_write_unit (
        .w_clk(w_clk),
        .w_rstn(w_rstn),
        .w_inc(w_inc),
        .r_ptr_sync(r2w_ptr),
        .w_addr(w_addr),
        .w_ptr_gray(w_ptr_gray),
        .w_full(w_full)
    );

    DF_SYNC #(.WIDTH(PTR_WIDTH)) write2read_sync_unit (
        .clk(r_clk),
        .rstn(r_rstn),
        .async_ip(w_ptr_gray),
        .sync_op(w2r_ptr)
    );

    FIFO_READ_CTRL #(.PTR_WIDTH(PTR_WIDTH)) fifo_read_unit (
        .r_clk(r_clk),
        .r_rstn(r_rstn),
        .r_inc(r_inc),
        .w_ptr_sync(w2r_ptr),
        .r_addr(r_addr),
        .r_ptr_gray(r_ptr_gray),
        .r_empty(r_empty)
    );

endmodule