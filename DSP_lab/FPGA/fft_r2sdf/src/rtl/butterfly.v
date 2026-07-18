module butterfly #(
    parameter INTEGER_BITS = 3,
    parameter FRACTION_BITS = 4
) (
    input wire  signed [(INTEGER_BITS+FRACTION_BITS):0] in1_real,
    input wire  signed [(INTEGER_BITS+FRACTION_BITS):0] in1_imag,
    
    input wire  signed [(INTEGER_BITS+FRACTION_BITS):0] in2_real,
    input wire  signed [(INTEGER_BITS+FRACTION_BITS):0] in2_imag,
    
    output wire signed [(INTEGER_BITS+FRACTION_BITS):0] out_add_real,
    output wire signed [(INTEGER_BITS+FRACTION_BITS):0] out_add_imag,
    
    output wire signed [(INTEGER_BITS+FRACTION_BITS):0] out_diff_real,
    output wire signed [(INTEGER_BITS+FRACTION_BITS):0] out_diff_imag
);
    
    complex_add #(
        .INTEGER_BITS(INTEGER_BITS),
        .FRACTION_BITS(FRACTION_BITS)
    ) adder1 (
        .in1_real(in1_real),
        .in1_imag(in1_imag),
        .in2_real(in2_real),
        .in2_imag(in2_imag),
        
        .out_real(out_add_real),
        .out_imag(out_add_imag)
    );

    complex_add #(
        .INTEGER_BITS(INTEGER_BITS),
        .FRACTION_BITS(FRACTION_BITS)
    ) adder2 (
        .in1_real(in1_real),
        .in1_imag(in1_imag),
        .in2_real(-in2_real),
        .in2_imag(-in2_imag),
        
        .out_real(out_diff_real),
        .out_imag(out_diff_imag)
    );

endmodule