module complex_add #(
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

    assign out_real = in1_real + in2_real;
    assign out_imag = in1_imag + in2_imag;
endmodule