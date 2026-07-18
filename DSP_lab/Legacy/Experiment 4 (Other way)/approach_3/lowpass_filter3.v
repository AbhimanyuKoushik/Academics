module LowpassFilter #(
    parameter integer INTEGER_BITS = 2,
    parameter integer FRACTION_BITS = 14,
    parameter integer NUM_TAPS = 100
) (
    input  wire clk,
    input  wire reset,
    
    input  wire signed [INTEGER_BITS+FRACTION_BITS : 0] inputSignalValue,
    output reg  signed [INTEGER_BITS+FRACTION_BITS : 0] outputSignalValue
);

    localparam TOTAL_BITS = INTEGER_BITS + FRACTION_BITS; 
    localparam ACCUM_BITS = 2 * TOTAL_BITS;
    
    localparam signed [ACCUM_BITS : 0] MAX_VAL =  (1 << TOTAL_BITS) - 1;
    localparam signed [ACCUM_BITS : 0] MIN_VAL = -(1 << TOTAL_BITS);     

    reg signed [TOTAL_BITS : 0] hValues [0 : NUM_TAPS-1];
    
    initial begin
        $readmemh("../FilterCoeffs.mem", hValues);
    end

    reg signed [TOTAL_BITS : 0] shiftReg [0 : NUM_TAPS-1];
    integer j;
    
    always @(posedge clk) begin
        if (reset) begin
            for (j = 0; j < NUM_TAPS; j = j + 1) begin
                shiftReg[j] <= 0;
            end
        end 
        else begin
            shiftReg[0] <= inputSignalValue;
            for (j = 1; j < NUM_TAPS; j = j + 1) begin
                shiftReg[j] <= shiftReg[j-1];
            end
        end
    end

    wire signed [ACCUM_BITS : 0] accumCascade [0 : NUM_TAPS];
    assign accumCascade[0] = 41'sd0;

    genvar i;
    
    generate
        for (i = 0; i < NUM_TAPS; i = i + 1) begin : unrolledMac
            MacStage #(
                .TOTAL_BITS(TOTAL_BITS),
                .ACCUM_BITS(ACCUM_BITS)
            ) tap (
                .xIn(shiftReg[i]),
                .hIn(hValues[i]),        
                .accumIn(accumCascade[i]),
                .accumOut(accumCascade[i+1])
            );
        end
    endgenerate

    wire signed [ACCUM_BITS : 0] shiftedAccumulator = accumCascade[NUM_TAPS] >>> FRACTION_BITS;
    
    always @(posedge clk) begin
        if (reset) begin
            outputSignalValue <= 0;
        end 
        else begin
            if (shiftedAccumulator > MAX_VAL) begin
                outputSignalValue <= MAX_VAL[TOTAL_BITS : 0];
            end 
            else if (shiftedAccumulator < MIN_VAL) begin
                outputSignalValue <= MIN_VAL[TOTAL_BITS : 0];
            end 
            else begin
                outputSignalValue <= shiftedAccumulator[TOTAL_BITS : 0];
            end
        end
    end

endmodule


module MacStage #(
    parameter integer TOTAL_BITS = 16,
    parameter integer ACCUM_BITS = 40
) (
    input  wire signed [TOTAL_BITS : 0] xIn,
    input  wire signed [TOTAL_BITS : 0] hIn,     
    input  wire signed [ACCUM_BITS : 0] accumIn,
    
    output wire signed [ACCUM_BITS : 0] accumOut
);

    assign accumOut = accumIn + (xIn * hIn);
endmodule