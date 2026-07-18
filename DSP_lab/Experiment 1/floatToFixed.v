module floatToFixed #(
    parameter integerBits = 2,
    parameter fractionBits = 10,
    parameter floatBits = 64
)(
    input wire [(floatBits-1) : 0] floatingValue,
    output wire [(integerBits+fractionBits-1) : 0] fixedPointValue
);

    localparam fixedBits = (integerBits+fractionBits);
    localparam bias = (floatBits == 64) ? 1023 : 127;
    localparam mantissaLength = (floatBits == 64) ? 52 : 23;
    localparam exponentLength = (floatBits == 64) ? 11 : 8;

    localparam [fixedBits-1:0] MAX_POS = {1'b0, {(fixedBits-1){1'b1}} };
    localparam [fixedBits-1:0] MAX_NEG = {1'b1, {(fixedBits-1){1'b0}} };

    wire [mantissaLength:0] significand;
    wire signed [exponentLength:0] exponent;
    wire sign;

    assign exponent = floatingValue[(floatBits-2):(floatBits-exponentLength-1)] - bias;
    assign sign = floatingValue[floatBits-1]; 
    assign significand[mantissaLength-1 : 0] = floatingValue[mantissaLength-1:0];
    assign significand[mantissaLength] = (exponent != -bias);

    wire signed [exponentLength:0] shiftAmount;
    wire [(fixedBits+mantissaLength+1):0] Container;
    wire [(fixedBits+mantissaLength+1):0] paddedSignificand; 
    wire [(fixedBits-1):0] truncatedMagnitude;
    wire [fixedBits:0] fixedPointMagnitude;
    wire roundBit;

    assign paddedSignificand = {{1'b0}, {fixedBits{1'b0}}, {significand}};
    assign shiftAmount = exponent + fractionBits - mantissaLength;
    assign Container = (shiftAmount >= 0) ? paddedSignificand << (shiftAmount+1) : paddedSignificand >> (-shiftAmount-1);
    assign truncatedMagnitude = Container[fixedBits : 1];
    assign roundBit = Container[0];
    assign fixedPointMagnitude = truncatedMagnitude+roundBit; 

    wire overflow, magnitudeOverflow, roundOverflow;
    assign magnitudeOverflow = (exponent >= (integerBits-1));
    assign roundOverflow = fixedPointMagnitude[fixedBits];
    assign overflow = magnitudeOverflow | roundOverflow;
    
    wire [(fixedBits-1):0] resultMagnitude;
    assign resultMagnitude = fixedPointMagnitude[(fixedBits-1):0];

    assign fixedPointValue = overflow ? (sign ? MAX_NEG : MAX_POS) :
                                 (sign ? (~resultMagnitude+1'b1) : resultMagnitude);
endmodule