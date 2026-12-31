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

    reg [PTR_WIDTH-1:0] saved_wptr;
    reg [PTR_WIDTH-1:0] saved_rptr;

    reg [DATA_SIZE-1:0] saved_mem [FIFO_DEPTH-1:0];

    integer wrt_itr;
    integer i;
    integer mem_match;
    integer error_count;

    initial begin

        $dumpfile("Async_FIFO.vcd");
        $dumpvars(0, Async_FIFO_TB);

        $readmemh("TB/fifo_wrt_stim.txt", Burst_Words);

        initialise();

        wrt_reset();
        rd_reset();

        error_count = 0;

        $display("\n========== ASYNC FIFO TESTBENCH ==========");

        wrt_data();

        check_full_write();

        $display("\n--- Starting Read Operations and Concurrently Remaining Write Operations ---");

        fork
            rd_data(0, BURST_LENGTH);
            wrt_remaining();
        join

        check_empty_read();

        if(error_count == 0)
            $display("\n========== ALL TESTS PASSED ==========");
        else
            $display("\n========== TESTS FAILED: %0d ERRORS ==========", error_count);

        #(READ_CLK_PERIOD * 3);
        $stop;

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
            w_rstn = 0;
            #(WRITE_CLK_PERIOD);
            w_rstn = 1;
            #(WRITE_CLK_PERIOD);
        end
    endtask

    task rd_reset;
        begin
            r_rstn = 0;
            #(READ_CLK_PERIOD);
            r_rstn = 1;
            #(READ_CLK_PERIOD);
        end
    endtask

    task wrt_data;
        begin
            $display("\n--- Writing Full Burst ---");
            for(wrt_itr = 0; wrt_itr < BURST_LENGTH; wrt_itr = wrt_itr + 1) begin
                @(negedge w_clk);
                w_data = Burst_Words[wrt_itr];
                w_inc = 1;

                @(posedge w_clk);
                #1 w_inc = 0;

                if(wrt_itr < FIFO_DEPTH) $display("WRITE ACCEPTED: Case %0d, Data: %h", wrt_itr+1, Burst_Words[wrt_itr]);
                else $display("WRITE ATTEMPTED WHILE FULL: Case %0d, Data: %h", wrt_itr+1, Burst_Words[wrt_itr]);
            end

            wait(w_full);
            $display("PASS: FIFO FULL condition detected");
        end
    endtask

    task check_full_write;
        begin
            $display("\n--- Testing Additional Write While Full ---");
            if(w_full) begin
                saved_wptr = DUT.fifo_write_unit.w_ptr;
                for(i = 0; i < FIFO_DEPTH; i = i + 1) saved_mem[i] = DUT.fifo_mem_unit.FIFO_MEM[i];

                @(negedge w_clk);
                w_data = 8'hA5;
                w_inc = 1;

                @(posedge w_clk);
                #1 w_inc = 0;

                if(DUT.fifo_write_unit.w_ptr === saved_wptr) $display("PASS: Write pointer unchanged");
                else begin
                    $display("FAIL: Write pointer advanced");
                    error_count = error_count + 1;
                end

                mem_match = 1;
                for(i = 0; i < FIFO_DEPTH; i = i + 1) begin
                    if(DUT.fifo_mem_unit.FIFO_MEM[i] !== saved_mem[i]) begin
                        $display("FAIL: Memory location %0d modified", i);
                        mem_match = 0;
                    end
                end

                if(mem_match) $display("PASS: FIFO memory unchanged");
                else error_count = error_count + 1;

                if(w_full) $display("PASS: FIFO remains FULL");
                else begin
                    $display("FAIL: FIFO FULL flag lost");
                    error_count = error_count + 1;
                end
            end else begin
                $display("FAIL: FIFO is not FULL");
                error_count = error_count + 1;
            end

        end
    endtask

    task rd_data;
        input integer start_idx;
        input integer count;

        integer i;

        begin

            for(i = 0; i < count; i = i + 1) begin

                @(negedge r_clk);
                while(r_empty) @(negedge r_clk);

                if(r_data !== Burst_Words[start_idx+i]) begin
                    $display("FAIL: Case %0d, Expected: %h, Got: %h", start_idx+i+1, Burst_Words[start_idx+i], r_data);
                    error_count = error_count + 1;
                end
                else
                    $display("PASS: Case %0d, Read Data: %h", start_idx+i+1, r_data);

                r_inc = 1;

                @(posedge r_clk);
                #1 r_inc = 0;

            end

        end
    endtask

    task wrt_remaining;
        begin

            for(wrt_itr = FIFO_DEPTH; wrt_itr < BURST_LENGTH; wrt_itr = wrt_itr + 1) begin

                @(negedge w_clk);

                while(w_full) @(negedge w_clk);

                w_data = Burst_Words[wrt_itr];
                w_inc = 1;

                @(posedge w_clk);
                #1 w_inc = 0;

                $display("WRITE ACCEPTED: Case %0d, Data: %h", wrt_itr+1, Burst_Words[wrt_itr]);

            end

            $display("PASS: Remaining burst words written");

        end
    endtask

    task check_empty_read;
        begin
            $display("\n--- Testing Read While Empty ---");

            wait(r_empty);

            if(r_empty) begin
                saved_rptr = DUT.fifo_read_unit.r_ptr;

                @(negedge r_clk);
                r_inc = 1;

                @(posedge r_clk);
                #1;
                r_inc = 0;

                if(DUT.fifo_read_unit.r_ptr === saved_rptr) $display("PASS: Read pointer unchanged");
                else begin
                    $display("FAIL: Read pointer advanced");
                    error_count = error_count + 1;
                end

                if(r_empty) $display("PASS: FIFO remains EMPTY");
                else begin
                    $display("FAIL: FIFO EMPTY flag lost");
                    error_count = error_count + 1;
                end

            end else begin
                $display("FAIL: FIFO is not EMPTY");
                error_count = error_count + 1;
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