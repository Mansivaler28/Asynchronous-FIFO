

module sync #(
    parameter WIDTH = 5     
)(
    input  wire             clk,    
    input  wire [WIDTH-1:0] din,    
    output reg  [WIDTH-1:0] dout    
);

    
    (* ASYNC_REG = "TRUE" *) reg [WIDTH-1:0] sync_ff1;

    

    always @(posedge clk) begin
        sync_ff1 <= din;      
        dout     <= sync_ff1; 
    end

endmodule