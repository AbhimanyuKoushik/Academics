module reorder_buffer #(
    parameter DATA_WIDTH = 16,
    parameter LOG2_N = 3
) (
    input wire clk,
    input wire reset,
    input wire write_en,
    input wire signed [DATA_WIDTH-1:0] in_real,
    input wire signed [DATA_WIDTH-1:0] in_imag,

    output wire signed [DATA_WIDTH-1:0] out_real,
    output wire signed [DATA_WIDTH-1:0] out_imag,
    output wire out_valid
);
    localparam N = 1 << LOG2_N;
    
    reg signed [2*DATA_WIDTH-1:0] ram_0 [0:N-1];
    reg signed [2*DATA_WIDTH-1:0] ram_1 [0:N-1];
    
    reg [LOG2_N-1:0] ptr;
    reg ping_pong_state;
    reg output_active;

    wire [LOG2_N-1:0] reversed_addr;
    
    genvar i;
    generate
        for (i = 0; i < LOG2_N; i = i + 1) begin : bit_rev
            assign reversed_addr[i] = ptr[LOG2_N - 1 - i];
        end
    endgenerate

    always @(posedge clk) begin
        if (reset) begin
            ptr <= 0;
            ping_pong_state <= 0;
            output_active <= 0;
        end else if (write_en) begin
            if (ping_pong_state == 0) begin
                ram_0[reversed_addr] <= {in_imag, in_real};
            end else begin
                ram_1[reversed_addr] <= {in_imag, in_real};
            end
            
            ptr <= ptr + 1;
            
            if (ptr == N - 1) begin
                ping_pong_state <= ~ping_pong_state;
                output_active <= 1;
            end
        end
    end

    wire [2*DATA_WIDTH-1:0] read_data;
    
    assign read_data = (ping_pong_state == 1) ? ram_0[ptr] : ram_1[ptr];
    
    assign out_real = output_active ? read_data[DATA_WIDTH-1:0] : 0;
    assign out_imag = output_active ? read_data[2*DATA_WIDTH-1:DATA_WIDTH] : 0;
    assign out_valid = output_active & (ptr == 0);

endmodule