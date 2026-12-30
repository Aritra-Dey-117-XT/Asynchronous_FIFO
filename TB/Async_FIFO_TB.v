`timescale 1ns/1ps
`include "../RTL/Async_FIFO_TOP.v"

module Async_FIFO_TB();

    parameter ADDR_SIZE = 3;
    parameter DATA_SIZE = 8;
    parameter FIFO_DEPTH = 8;
    parameter PTR_WIDTH = 4;

    parameter BURST_LENGTH = 10;
    parameter WRITE_CLK_PERIOD = 50;
    parameter READ_CLK_PERIOD = 100;

    reg w_clk;
    reg w_rstn;
    reg w_inc;
    reg [DATA_SIZE-1:0] w_data;
    reg r_clk;
    reg r_rstn;
    reg r_inc;
    wire [DATA_SIZE-1:0] r_data;
    wire w_full;
    wire r_empty;

    reg [DATA_SIZE-1:0] Burst_Words [BURST_LENGTH-1:0];

    integer wrt_itr, rd_itr;

    initial begin
        $dumpfile("Async_FIFO.vcd");
        $dumpvars(0, Async_FIFO_TB);

        $readmemh("TB/fifo_wrt_stim.txt", Burst_Words);
        $monitor("Write Data is: %h", w_data);

        initialise();
        wrt_reset();
        wrt_data();
    end

    initial begin

        rd_reset();
        wait(!r_empty);
        rd_data();

        #(READ_CLK_PERIOD * 3) $stop;
    end

    task initialise;
        begin
            w_clk = 0;
            w_rstn = 1;
            w_inc = 0;
            w_data = 0;
            r_clk = 0;
            r_rstn = 1;
            r_inc = 0;
        end
    endtask

    task wrt_reset;
        begin
            #(WRITE_CLK_PERIOD) w_rstn = 0;
            #(WRITE_CLK_PERIOD) w_rstn = 1;
            #(WRITE_CLK_PERIOD);
        end
    endtask

    task rd_reset;
        begin
            #(READ_CLK_PERIOD) r_rstn = 0;
            #(READ_CLK_PERIOD) r_rstn = 1;
            #(READ_CLK_PERIOD);
        end
    endtask

    task wrt_data;
        begin
            for(wrt_itr = 0; wrt_itr < BURST_LENGTH; wrt_itr = wrt_itr + 1) begin
                @(negedge w_clk);

                while(w_full)
                    @(negedge w_clk);

                w_data = Burst_Words[wrt_itr];
                w_inc = 1;

                @(negedge w_clk);
                w_inc = 0;
            end
        end
    endtask

    task rd_data;
        begin
            for(rd_itr = 0; rd_itr < BURST_LENGTH; rd_itr = rd_itr + 1) begin
                @(negedge r_clk);

                while(r_empty)
                    @(negedge r_clk);

                if(r_data !== Burst_Words[rd_itr])
                    $display("FAIL: Case %0d, Expected: %h, Got: %h",
                            rd_itr+1, Burst_Words[rd_itr], r_data);
                else
                    $display("PASS: Case %0d, Read Data: %h",
                            rd_itr+1, r_data);

                r_inc = 1;

                @(negedge r_clk);
                r_inc = 0;
            end
        end
    endtask

    always #(WRITE_CLK_PERIOD/2) w_clk = ~w_clk;
    always #(READ_CLK_PERIOD/2) r_clk = ~r_clk;

    ASYNC_FIFO_TOP #(
        .ADDR_SIZE(ADDR_SIZE),
        .DATA_SIZE(DATA_SIZE),
        .FIFO_DEPTH(FIFO_DEPTH),
        .PTR_WIDTH(PTR_WIDTH)
    ) DUT (
        .w_clk(w_clk),
        .w_rstn(w_rstn),
        .w_inc(w_inc),
        .w_data(w_data),
        .r_clk(r_clk),
        .r_rstn(r_rstn),
        .r_inc(r_inc),
        .r_data(r_data),
        .w_full(w_full),
        .r_empty(r_empty)
    );

endmodule