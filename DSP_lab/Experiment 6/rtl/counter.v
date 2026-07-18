module counter #(
    parameter COUNTER_BITS = 3
) (
    input wire clk,
    input wire reset,

    output wire [(COUNTER_BITS-1):0] counter_val
);
    reg [(COUNTER_BITS-1):0] current_state;
    wire [(COUNTER_BITS-1):0] next_state;
    
    assign next_state = current_state + 1;

    always @(posedge clk) begin
        if(reset) current_state <= 0;
        else current_state <= next_state;
    end
    
    assign counter_val = current_state;
endmodule