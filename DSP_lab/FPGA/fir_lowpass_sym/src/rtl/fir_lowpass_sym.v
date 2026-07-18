module fir_lowpass_sym #(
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
    localparam PRE_ADD_WIDTH = DATA_WIDTH + 1; 
    localparam PRODUCT_WIDTH = PRE_ADD_WIDTH + DATA_WIDTH;
    
    localparam GUARD_BITS = $clog2(NUM_TAPS / 2);
    localparam ACCUM_WIDTH = PRODUCT_WIDTH + GUARD_BITS;
    localparam COUNTER_BITS = $clog2(NUM_TAPS / 2);
    
    // Saturation limits to prevent analog wrap-around distortion
    localparam signed [ACCUM_WIDTH-1 : 0] MAX_VAL =  (1 << (DATA_WIDTH - 1)) - 1;
    localparam signed [ACCUM_WIDTH-1 : 0] MIN_VAL = -(1 << (DATA_WIDTH - 1));

    reg signed [DATA_WIDTH-1 : 0] storedSignalValues [0 : NUM_TAPS-1];
    reg signed [ACCUM_WIDTH-1 : 0] internalAccumulator;

    wire [COUNTER_BITS-1 : 0] counterState;
    wire macDone;
    
    // ----------------------------------------------------
    // ROM Instantiation (Combines with Python Script)
    // ----------------------------------------------------
    wire signed [DATA_WIDTH-1 : 0] hValue_from_rom;

    coeff_rom u_h_rom (
        .addr(counterState),
        .data(hValue_from_rom)
    );

    // ----------------------------------------------------
    // Control Logic
    // ----------------------------------------------------
    Counter #(
        .COUNTER_BITS(COUNTER_BITS),
        .MAX_COUNT((NUM_TAPS / 2) - 1)  // Counts exactly 0 to 49
    ) counter_inst (
        .clk(clk),
        .reset(reset),
        .counterState(counterState),
        .isMax(macDone)
    );

    // ----------------------------------------------------
    // DSP Math Pipeline (Folded Architecture)
    // ----------------------------------------------------
    wire signed [PRE_ADD_WIDTH-1 : 0] preAddResult;
    assign preAddResult = storedSignalValues[counterState] + storedSignalValues[NUM_TAPS - 1 - counterState];

    wire signed [PRODUCT_WIDTH-1 : 0] product;
    assign product = preAddResult * hValue_from_rom; // Fed directly from ROM

    wire signed [ACCUM_WIDTH-1 : 0] currentSum;
    assign currentSum = internalAccumulator + product;

    wire signed [ACCUM_WIDTH-1 : 0] shiftedSum = currentSum >>> FRACTION_BITS;

    // ----------------------------------------------------
    // State Updates & Saturation
    // ----------------------------------------------------
    integer i;
    always @(posedge clk) begin
        if (reset) begin
            internalAccumulator <= 0;
            outputReady <= 0;
            outputSignalValue <= 0;
            for(i = 0; i < NUM_TAPS; i = i + 1) begin
                storedSignalValues[i] <= 0;
            end
        end else begin
            if (macDone) begin
                // 1. Shift the delay line
                storedSignalValues[0] <= inputSignalValue;
                for(i = 1; i < NUM_TAPS; i = i + 1) begin
                    storedSignalValues[i] <= storedSignalValues[i-1];
                end
                
                // 2. Apply Saturation/Clipping to the final sum
                if (shiftedSum > MAX_VAL) begin
                    outputSignalValue <= MAX_VAL[DATA_WIDTH-1 : 0];
                end else if (shiftedSum < MIN_VAL) begin
                    outputSignalValue <= MIN_VAL[DATA_WIDTH-1 : 0];
                end else begin
                    outputSignalValue <= shiftedSum[DATA_WIDTH-1 : 0];
                end
                
                outputReady <= 1'b1;
                internalAccumulator <= 0; 
            end else begin
                // Accumulate while waiting for 50 cycles
                internalAccumulator <= currentSum;
                outputReady <= 1'b0;
            end
        end
    end

endmodule

// ----------------------------------------------------
// Submodule: Counter
// ----------------------------------------------------
module Counter #(
    parameter integer COUNTER_BITS = 7,
    parameter integer MAX_COUNT = 49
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