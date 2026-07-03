module async_fifo #(
    parameter DSIZE = 8,
    parameter ASIZE = 4
)(
    input  wire             wclk,
    input  wire             wrst_n,
    input  wire             winc,
    input  wire [DSIZE-1:0] wdata,
    input  wire             rclk,
    input  wire             rrst_n,
    input  wire             rinc,
    output wire [DSIZE-1:0] rdata,
    output wire             wfull,
    output wire             rempty
);
    wire [ASIZE:0]   wptr_gray, rptr_gray;
    wire [ASIZE:0]   wptr_sync, rptr_sync;
    wire [ASIZE-1:0] waddr, raddr;

    fifo_wr_ctrl #(ASIZE) wr_ctrl (
        .wclk      (wclk),
        .wrst_n    (wrst_n),
        .winc      (winc),
        .rptr_sync (rptr_sync),
        .wptr_gray (wptr_gray),
        .wfull     (wfull),
        .waddr     (waddr)
    );

    fifo_rd_ctrl #(ASIZE) rd_ctrl (
        .rclk      (rclk),
        .rrst_n    (rrst_n),
        .rinc      (rinc),
        .wptr_sync (wptr_sync),
        .rptr_gray (rptr_gray),
        .rempty    (rempty),
        .raddr     (raddr)
    );

    fifo_mem #(DSIZE, ASIZE) mem (
        .wclk  (wclk),
        .wen   (winc & ~wfull),
        .waddr (waddr),
        .raddr (raddr),
        .wdata (wdata),
        .rdata (rdata)
    );

    sync #(ASIZE+1) sync_rptr (
        .clk  (wclk),
        .din  (rptr_gray),
        .dout (rptr_sync)
    );

    sync #(ASIZE+1) sync_wptr (
        .clk  (rclk),
        .din  (wptr_gray),
        .dout (wptr_sync)
    );
endmodule