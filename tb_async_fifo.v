`timescale 1ns/1ps

module tb_async_fifo;

    parameter DSIZE = 8;
    parameter ASIZE = 4;

    reg        wclk, rclk;
    reg        wrst_n, rrst_n;
    reg        winc, rinc;
    reg  [7:0] wdata;
    wire [7:0] rdata;
    wire       wfull, rempty;

    async_fifo #(DSIZE, ASIZE) dut (
        .wclk   (wclk),
        .wrst_n (wrst_n),
        .winc   (winc),
        .wdata  (wdata),
        .rclk   (rclk),
        .rrst_n (rrst_n),
        .rinc   (rinc),
        .rdata  (rdata),
        .wfull  (wfull),
        .rempty (rempty)
    );

    initial wclk = 0;
    always #5 wclk = ~wclk;

    initial rclk = 0;
    always #6.5 rclk = ~rclk;

    integer i;

    
    initial begin
        #5000;
        $display("⏰ TIMEOUT! Simulation stuck at time %0t", $time);
        $finish;
    end

    initial begin
        $dumpfile("async_fifo.vcd");
        $dumpvars(0, tb_async_fifo);
        
        wrst_n = 0; rrst_n = 0;
        winc   = 0; rinc   = 0;
        wdata  = 8'h00;
        #20;

        wrst_n = 1; rrst_n = 1;
        #10;

        
        $display("=== Writing 8 values ===");
        for (i = 1; i <= 8; i = i + 1) begin
            @(posedge wclk);
            winc  = 1;
            wdata = i * 8'h11;
            $display("Write [%0d]: 0x%h | wfull=%b", i, wdata, wfull);
        end
        @(posedge wclk);
        winc = 0;
        #50;

        
        $display("=== Reading 8 values ===");
        for (i = 0; i < 8; i = i + 1) begin
            @(posedge rclk);
            rinc = 1;
            @(negedge rclk);  
            $display("Read [%0d]: 0x%h | rempty=%b", i, rdata, rempty);
        end
        @(posedge rclk);
        rinc = 0;
        #30;

        
        $display("=== Full condition test ===");
        winc  = 1;
        wdata = 8'hAA;
        repeat(16) begin
            @(posedge wclk);
            wdata = wdata + 1;
            $display("Write | wfull=%b", wfull);
        end
        winc = 0;
        #20;
        $display("wfull = %b (1 hona chahiye)", wfull);

        
        $display("=== Empty condition test ===");
        rinc = 1;
        repeat(16) begin
            @(posedge rclk);
            $display("Read | rempty=%b", rempty);
        end
        rinc = 0;
        #20;
        $display("rempty = %b (1 hona chahiye)", rempty);

        #100;
        $display("=== Simulation Done! ===");
        $finish;
    end

endmodule