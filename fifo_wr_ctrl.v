
module fifo_wr_ctrl #(
    parameter ASIZE = 4
)(
    input  wire             wclk,
    input  wire             wrst_n,
    input  wire             winc,
    input  wire [ASIZE:0]   rptr_sync,
    output reg  [ASIZE:0]   wptr_gray,
    output wire             wfull,
    output wire [ASIZE-1:0] waddr
);

    reg  [ASIZE:0] wptr;
    wire [ASIZE:0] wptr_next;
    wire [ASIZE:0] wgray_next;

    assign wptr_next = wptr + (winc & ~wfull);
    assign wgray_next = wptr_next ^ (wptr_next >> 1);
    assign waddr = wptr[ASIZE-1:0];

    
    assign wfull = (wptr_gray == {~rptr_sync[ASIZE:ASIZE-1],
                                    rptr_sync[ASIZE-2:0]});

    always @(posedge wclk or negedge wrst_n) begin
        if (!wrst_n) begin
            wptr      <= 0;
            wptr_gray <= 0;
        end else begin
            wptr      <= wptr_next;
            wptr_gray <= wgray_next;
        end
    end

endmodule