module PipelinedLowpass1 #(
    parameter integer INTEGER_BITS = 2,
    parameter integer FRACTION_BITS = 14,
    parameter integer NUM_TAPS = 100
) (
    input  wire clk,
    input  wire reset,
    
    input  wire signed [INTEGER_BITS+FRACTION_BITS : 0] inputSignalValue,
    output reg  signed [INTEGER_BITS+FRACTION_BITS : 0] outputSignalValue,
    output reg  outputReady
);

    localparam DATA_WIDTH = INTEGER_BITS + FRACTION_BITS + 1;
    localparam GUARD_BITS = $clog2(NUM_TAPS);
    localparam ACCUM_WIDTH = (2 * DATA_WIDTH) + GUARD_BITS;
    localparam COUNTER_BITS = $clog2(NUM_TAPS);
    
    reg signed [DATA_WIDTH-1 : 0] storedSignalValues [0 : NUM_TAPS-1];
    reg signed [DATA_WIDTH-1 : 0] hValues [0 : NUM_TAPS-1];
    reg signed [ACCUM_WIDTH-1 : 0] internalAccumulator;

    wire [COUNTER_BITS-1 : 0] counterState;
    wire macDone;
    reg  macDoneReg;

    initial begin
        $readmemh("FilterCoeffs.mem", hValues);
    end

    Counter #(
        .COUNTER_BITS(COUNTER_BITS),
        .MAX_COUNT(NUM_TAPS - 1)
    ) counter_inst (
        .clk(clk),
        .reset(reset),
        .counterState(counterState),
        .isMax(macDone)
    );

    wire signed [2*DATA_WIDTH-1 : 0] product;
    reg  signed [2*DATA_WIDTH-1 : 0] productReg;

    assign product = storedSignalValues[counterState] * hValues[counterState];

    always @(posedge clk) begin
        if (reset) begin
            productReg <= 0;
            macDoneReg <= 0;
        end 
        
        else begin
            productReg <= product;
            macDoneReg <= macDone;
        end
    end

    wire signed [ACCUM_WIDTH-1 : 0] currentSum;
    assign currentSum = internalAccumulator + productReg;

    integer i;
    always @(posedge clk) begin
        if (reset) begin
            internalAccumulator <= 0;
            outputReady <= 0;
            outputSignalValue <= 0;
            for(i = 0; i < NUM_TAPS; i = i + 1) begin
                storedSignalValues[i] <= 0;
            end
        end
        
        else begin
            if (macDone) begin
                storedSignalValues[0] <= inputSignalValue;
                for(i = 1; i < NUM_TAPS; i = i + 1) begin
                    storedSignalValues[i] <= storedSignalValues[i-1];
                end
            end
            
            if (macDoneReg) begin
                outputSignalValue <= currentSum[FRACTION_BITS + DATA_WIDTH - 1 : FRACTION_BITS];
                outputReady <= 1'b1;
                internalAccumulator <= 0; 
            end
            
            else begin
                internalAccumulator <= currentSum;
                outputReady <= 1'b0;
            end
        end
    end

endmodule

module Counter #(
    parameter integer COUNTER_BITS = 7,
    parameter integer MAX_COUNT = 99
) (
    input wire clk,
    input wire reset,
    
    output wire [COUNTER_BITS-1:0] counterState,
    output wire isMax
);
    reg [COUNTER_BITS-1:0] currentState;

    always @(posedge clk) begin
        if (reset) begin
            currentState <= 0;
        end else begin
            if (currentState == MAX_COUNT) begin
                currentState <= 0;
            end else begin
                currentState <= currentState + 1;
            end
        end
    end

    assign counterState = currentState;
    assign isMax = (currentState == MAX_COUNT);
endmodule