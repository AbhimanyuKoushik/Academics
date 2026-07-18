module sub_decimator #(
    parameter INTEGER_BITS = 3,
    parameter FRACTION_BITS = 4,
    parameter STAGE_BACKWARD = 1 
) (
    input wire clk,
    input wire reset, 
    input counter_bit_input,

    input wire signed [(INTEGER_BITS+FRACTION_BITS):0] in_real,
    input wire signed [(INTEGER_BITS+FRACTION_BITS):0] in_imag,

    input wire signed [(INTEGER_BITS+FRACTION_BITS):0] twiddle_real,
    input wire signed [(INTEGER_BITS+FRACTION_BITS):0] twiddle_imag,

    output wire signed [(INTEGER_BITS+FRACTION_BITS):0] out_real,
    output wire signed [(INTEGER_BITS+FRACTION_BITS):0] out_imag
);

    localparam TOTAL_BITS = INTEGER_BITS + FRACTION_BITS + 1;
    localparam ACCUM_BITS = 2 * TOTAL_BITS;

    wire signed [(TOTAL_BITS-1):0] bfu_add_real_out;
    wire signed [(TOTAL_BITS-1):0] bfu_add_imag_out;
    
    wire signed [(TOTAL_BITS-1):0] bfu_diff_real_out;
    wire signed [(TOTAL_BITS-1):0] bfu_diff_imag_out;

    wire signed [(2*TOTAL_BITS-1):0] delay_block_in; // Need to store both imaginary and real, hence double len
    wire signed [(2*TOTAL_BITS-1):0] delay_block_out; // [TOTAL_BITS-1:0] is real, rest is imaginary

    wire signed [(TOTAL_BITS-1):0] mul_out_real;
    wire signed [(TOTAL_BITS-1):0] mul_out_imag;

    butterfly #(
        .INTEGER_BITS(INTEGER_BITS),
        .FRACTION_BITS(FRACTION_BITS)
    ) bfu1 (
        .in1_real(delay_block_out[TOTAL_BITS-1:0]),
        .in1_imag(delay_block_out[2*TOTAL_BITS-1:TOTAL_BITS]),

        .in2_real(in_real),
        .in2_imag(in_imag),

        .out_add_real(bfu_add_real_out),
        .out_add_imag(bfu_add_imag_out),

        .out_diff_real(bfu_diff_real_out),
        .out_diff_imag(bfu_diff_imag_out)
    );

    complex_mul #(
        .INTEGER_BITS(INTEGER_BITS),
        .FRACTION_BITS(FRACTION_BITS)
    ) multiplier1 (
        .in1_real(delay_block_out[(TOTAL_BITS-1):0]),
        .in1_imag(delay_block_out[(2*TOTAL_BITS-1):TOTAL_BITS]),

        .in2_real(twiddle_real),
        .in2_imag(twiddle_imag),

        .out_real(mul_out_real),
        .out_imag(mul_out_imag)
    );

    assign delay_block_in = counter_bit_input ? {bfu_diff_imag_out, bfu_diff_real_out} : {in_imag, in_real};

    shift_register_logic #(
        .DEPTH((1 << STAGE_BACKWARD)),
        .WIDTH(2*TOTAL_BITS) // both imaginary and real have to be passed
    ) srl1 (
        .clk(clk),
        .reset(reset),
        
        .in_val(delay_block_in),
        
        .out_val(delay_block_out)
    );

    assign out_real = counter_bit_input ? bfu_add_real_out : mul_out_real;
    assign out_imag = counter_bit_input ? bfu_add_imag_out : mul_out_imag;
endmodule