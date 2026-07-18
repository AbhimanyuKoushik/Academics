module decimator #(
    parameter INTEGER_BITS = 3,
    parameter FRACTION_BITS = 4,
    parameter STAGE_BACKWARD = 1,
    parameter MAX_STAGES = 3
) (
    input wire clk,
    input wire reset,
    input wire [(MAX_STAGES-1):0] counter_bits,
    input wire signed [(INTEGER_BITS+FRACTION_BITS):0] in_val_real,
    input wire signed [(INTEGER_BITS+FRACTION_BITS):0] in_val_imag,

    output wire signed [(INTEGER_BITS+FRACTION_BITS):0] out_val_real,
    output wire signed [(INTEGER_BITS+FRACTION_BITS):0] out_val_imag
);
    localparam TOTAL_BITS = INTEGER_BITS + FRACTION_BITS + 1;

    reg signed [(2*TOTAL_BITS)-1:0] twiddle_factors [0:(1 << (MAX_STAGES-1))-1];

    initial begin
        $readmemh("data/twiddle_factors.mem", twiddle_factors);
    end

    wire signed [2*TOTAL_BITS-1:0] current_twiddle_factor;
    wire [(MAX_STAGES-2):0] twiddle_address; // Unsigned, sizing to N/2 max index
    wire signed [TOTAL_BITS-1:0] current_twiddle_factor_real;
    wire signed [TOTAL_BITS-1:0] current_twiddle_factor_imag;

    assign twiddle_address = (counter_bits & ((1 << STAGE_BACKWARD) - 1)) << (MAX_STAGES - 1 - STAGE_BACKWARD);
    assign current_twiddle_factor = twiddle_factors[twiddle_address];
    
    assign current_twiddle_factor_real = current_twiddle_factor[(TOTAL_BITS-1):0];
    assign current_twiddle_factor_imag = current_twiddle_factor[(2*TOTAL_BITS-1):TOTAL_BITS];

    sub_decimator #(
        .INTEGER_BITS(INTEGER_BITS),
        .FRACTION_BITS(FRACTION_BITS),
        .STAGE_BACKWARD(STAGE_BACKWARD)
    ) sdf1 (
        .clk(clk),
        .reset(reset),
        .counter_bit_input(counter_bits[STAGE_BACKWARD]), 

        .in_real(in_val_real),
        .in_imag(in_val_imag),

        .twiddle_real(current_twiddle_factor_real),
        .twiddle_imag(current_twiddle_factor_imag),

        .out_real(out_val_real),
        .out_imag(out_val_imag)
    );

endmodule
