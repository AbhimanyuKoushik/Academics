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
    
    integer i;
    
    reg signed [TOTAL_BITS : 0] storedSignalValues [0 : NUM_TAPS-1];
    reg signed [TOTAL_BITS : 0] hValues [0 : NUM_TAPS-1];
    reg signed [ACCUM_BITS : 0] internalAccumulator;
    reg signed [17:0] symmetricSum;

    initial begin
        $readmemh("../FilterCoeffs.mem", hValues);
    end

    always @(posedge clk) begin
        if (reset) begin
            for (i = 0; i < NUM_TAPS; i = i + 1) begin
                storedSignalValues[i] <= 0;
            end
        end 
        else begin
            storedSignalValues[0] <= inputSignalValue;
            
            for (i = 1; i < NUM_TAPS; i = i + 1) begin
                storedSignalValues[i] <= storedSignalValues[i-1];
            end
        end
    end
    
    always @(*) begin
        internalAccumulator = 0;
        
        for (i = 0; i < NUM_TAPS/2; i = i + 1) begin
            symmetricSum = storedSignalValues[i] + storedSignalValues[NUM_TAPS - 1 - i];
            internalAccumulator = internalAccumulator + (hValues[i] * symmetricSum);
        end
    end

    wire signed [ACCUM_BITS : 0] shiftedAccumulator = internalAccumulator >>> FRACTION_BITS;
    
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