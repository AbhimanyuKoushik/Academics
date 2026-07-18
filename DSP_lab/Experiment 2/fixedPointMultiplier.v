module fixedPointMultiplier #(
    parameter INTEGER_BITS  = 6,
    parameter FRACTION_BITS = 22
) (
    input  wire [INTEGER_BITS+FRACTION_BITS-1:0] in1,
    input  wire [INTEGER_BITS+FRACTION_BITS-1:0] in2,
    output wire [2*(INTEGER_BITS+FRACTION_BITS)-1:0] out
);

    localparam FIXED_BITS  = INTEGER_BITS + FRACTION_BITS;
    localparam TOTAL_WIDTH = 2 * FIXED_BITS;

    wire in1_sign = in1[FIXED_BITS-1];
    wire in2_sign = in2[FIXED_BITS-1];
    wire output_sign = in1_sign ^ in2_sign;

    wire [FIXED_BITS-1:0] abs_in1 = in1_sign ? (~in1 + 1'b1) : in1;
    wire [FIXED_BITS-1:0] abs_in2 = in2_sign ? (~in2 + 1'b1) : in2;

    wire [TOTAL_WIDTH-1:0] current_sum [FIXED_BITS:0];
    assign current_sum[0] = {TOTAL_WIDTH{1'b0}};

    genvar i;
    generate
        for(i = 0; i < FIXED_BITS; i = i+1) begin : MAC_LOOP
            
            wire [TOTAL_WIDTH-1:0] partial_product;
            assign partial_product = {TOTAL_WIDTH{abs_in2[i]}} & ({{FIXED_BITS{1'b0}}, abs_in1} << i);

            pureFixedPointAdder #(
                .INTEGER_BITS(2 * INTEGER_BITS),
                .FRACTION_BITS(2 * FRACTION_BITS)
            ) adder_inst (
                .in1(current_sum[i]),
                .in2(partial_product),
                .out(current_sum[i+1])
            );
        end
    endgenerate

    wire [TOTAL_WIDTH-1:0] unsigned_result = current_sum[FIXED_BITS];
    assign out = output_sign ? (~unsigned_result + 1'b1) : unsigned_result;
endmodule

module pureFixedPointAdder #(
    parameter INTEGER_BITS    = 6,
    parameter FRACTION_BITS   = 22
) (
    input  wire [(INTEGER_BITS+FRACTION_BITS-1):0] in1,
    input  wire [(INTEGER_BITS+FRACTION_BITS-1):0] in2,  
    output wire [(INTEGER_BITS+FRACTION_BITS-1):0] out
);
    localparam FIXED_BITS = INTEGER_BITS + FRACTION_BITS;
    wire [FIXED_BITS:0] carryIns;

    assign carryIns[0] = 1'b0;

    genvar i;
    generate
        for(i = 0; i < FIXED_BITS; i = i+1) begin : RIPPLE_ADDER
            assign out[i] = in1[i] ^ in2[i] ^ carryIns[i];
            assign carryIns[i+1] = (in1[i] & in2[i]) | (carryIns[i] & (in1[i] ^ in2[i]));
        end
    endgenerate
endmodule