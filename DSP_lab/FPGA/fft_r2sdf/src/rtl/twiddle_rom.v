// Auto-generated Twiddle Factors ROM for 8-point FFT
// Format: Q6.4 (11 bits per component)

module twiddle_rom (
    input  wire [1:0] addr,
    output reg signed [21:0] twiddle_out
);

    always @(*) begin
        case(addr)
            2'd0: twiddle_out = 22'h000010;
            2'd1: twiddle_out = 22'h3fa80b;
            2'd2: twiddle_out = 22'h3f8000;
            2'd3: twiddle_out = 22'h3faff5;
            default: twiddle_out = 22'h0;
        endcase
    end
endmodule
