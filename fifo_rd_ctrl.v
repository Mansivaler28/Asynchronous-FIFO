
module fifo_rd_ctrl #(
    parameter ASIZE = 4
)(
    input  wire             rclk,
    input  wire             rrst_n,
    input  wire             rinc,
    input  wire [ASIZE:0]   wptr_sync,
    output reg  [ASIZE:0]   rptr_gray,
    output wire             rempty,
    output wire [ASIZE-1:0] raddr
);

    reg  [ASIZE:0] rptr;
    wire [ASIZE:0] rptr_next;
    wire [ASIZE:0] rgray_next;

    assign rptr_next  = rptr + (rinc & ~rempty);
    assign rgray_next = rptr_next ^ (rptr_next >> 1);
    assign raddr      = rptr[ASIZE-1:0];

    assign rempty = (rptr_gray == wptr_sync);

    always @(posedge rclk or negedge rrst_n) begin
        if (!rrst_n) begin
            rptr      <= 0;
            rptr_gray <= 0;
        end else begin
            rptr      <= rptr_next;
            rptr_gray <= rgray_next;
        end
    end

endmodule