module fixedPointAdderSubtractor #(
    parameter INTEGER_BITS    = 3,
    parameter FRACTION_BITS   = 14
) (
    input  wire subtract, 
    input  wire carryIn,
    input  wire [(INTEGER_BITS+FRACTION_BITS-1):0] in1,
    input  wire [(INTEGER_BITS+FRACTION_BITS-1):0] in2,  
    output wire [(INTEGER_BITS+FRACTION_BITS-1):0] out,
    output wire carryOut
);
    localparam FIXED_BITS = INTEGER_BITS + FRACTION_BITS;
    
    wire [FIXED_BITS-1:0] neg_pos_in2;
    wire [FIXED_BITS:0] carryIns;

    assign neg_pos_in2 = subtract ? ((~in2) + 1'b1) : in2;
    assign carryIns[0] = carryIn;

    genvar i;
    generate
        for(i = 0; i < FIXED_BITS; i = i+1) begin : ADDERS
            oneBitAdder insts(
                .in1(in1[i]),
                .in2(neg_pos_in2[i]),
                .carryIn(carryIns[i]),
                .sum(out[i]),
                .carryOut(carryIns[i+1])
            );
        end
    endgenerate

    assign carryOut = carryIns[FIXED_BITS];
endmodule

module oneBitAdder (
    input in1,
    input in2,
    input carryIn,
    output sum,
    output carryOut
);
    assign sum = (in1 ^ in2) ^ carryIn;
    assign carryOut = (carryIn ? (in1 | in2) : (in1 & in2));
endmodule