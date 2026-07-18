module complex_mul #(
    parameter INTEGER_BITS = 3,
    parameter FRACTION_BITS = 4
) (
    input wire  signed [(INTEGER_BITS+FRACTION_BITS):0] in1_real,
    input wire  signed [(INTEGER_BITS+FRACTION_BITS):0] in1_imag,
    
    input wire  signed [(INTEGER_BITS+FRACTION_BITS):0] in2_real,
    input wire  signed [(INTEGER_BITS+FRACTION_BITS):0] in2_imag,

    output wire signed [(INTEGER_BITS+FRACTION_BITS):0] out_real,
    output wire signed [(INTEGER_BITS+FRACTION_BITS):0] out_imag
);

    localparam TOTAL_BITS = INTEGER_BITS + FRACTION_BITS + 1;
    localparam ACCUM_BITS = 2 * TOTAL_BITS;

    wire signed [(ACCUM_BITS-1):0] M1;
    wire signed [(ACCUM_BITS-1):0] M2;
    wire signed [(ACCUM_BITS-1):0] M3;

    wire signed [(ACCUM_BITS-1):0] expanded_out_real;
    wire signed [(ACCUM_BITS-1):0] expanded_out_imag;

    assign M1 = in2_real * (in1_real + in1_imag);
    assign M2 = in1_real * (in2_imag - in2_real);
    assign M3 = in1_imag * (in2_real + in2_imag);

    assign expanded_out_real = M1 - M3;
    assign expanded_out_imag = M1 + M2;

    assign out_real = expanded_out_real[(TOTAL_BITS+FRACTION_BITS-1):FRACTION_BITS];
    assign out_imag = expanded_out_imag[(TOTAL_BITS+FRACTION_BITS-1):FRACTION_BITS];

endmodule