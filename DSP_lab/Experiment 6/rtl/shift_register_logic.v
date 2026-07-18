module shift_register_logic #(
    parameter DEPTH = 3,
    parameter WIDTH = 17
) (
    input wire reset,
    input wire clk,
    input wire signed  [(WIDTH-1):0] in_val,
    
    output wire signed [(WIDTH-1):0] out_val
);
    reg signed [(WIDTH-1):0] delay_line [(DEPTH-1):0];
    integer i;

    always @(posedge clk) begin
        if(reset) begin
            for(i = 0; i < DEPTH; i = i+1) delay_line[i] <= 0;
        end else begin
            delay_line[0] <= in_val;
            for(i = 1; i < DEPTH; i = i+1) delay_line[i] <= delay_line[i-1];
        end
    end

    assign out_val = delay_line[DEPTH-1];
endmodule
