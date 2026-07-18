module PipelinedLowpass #(
    parameter INTEGER_BITS = 2,
    parameter FRACTION_BITS = 14,
    parameter NUM_TAPS = 100
) (
    input  wire clk,
    input  wire reset,
    input  wire signed [(INTEGER_BITS+FRACTION_BITS):0] inputSignalValue,
    output wire signed [(INTEGER_BITS+FRACTION_BITS):0] outputSignalValue
);
    localparam TOTAL_BITS = INTEGER_BITS + FRACTION_BITS;
    localparam ACCUM_BITS = 2 * TOTAL_BITS;
    localparam NUM_PAIRS  = NUM_TAPS / 2;
    
    localparam signed [ACCUM_BITS:0] MAX_VAL =  (1 << TOTAL_BITS) - 1;
    localparam signed [ACCUM_BITS:0] MIN_VAL = -(1 << TOTAL_BITS);     

    integer i;

    reg signed [TOTAL_BITS : 0] storedSignalValues [0 : NUM_PAIRS-1]; 
    reg signed [TOTAL_BITS : 0] hValues            [0 : NUM_PAIRS-1];
    
    reg signed [TOTAL_BITS : 0] pipelineRegisters  [1 : NUM_PAIRS]; 
    reg signed [ACCUM_BITS : 0] pipelineRegsAdder  [1 : NUM_PAIRS-1];
    
    reg signed [TOTAL_BITS : 0] finalOutputReg;

    reg signed [ACCUM_BITS : 0] multipliedValues   [0 : NUM_PAIRS-1];
    reg signed [ACCUM_BITS : 0] adderValues        [0 : NUM_PAIRS-1];
    
    reg signed [ACCUM_BITS : 0] preSaturatedShift;
    reg signed [ACCUM_BITS : 0] shiftedOutput;

    initial begin
        $readmemh("FilterCoeffs.mem", hValues);
    end

    always @(posedge clk) begin
        if (reset) begin
            for (i = 0; i < NUM_PAIRS; i = i + 1) begin
                storedSignalValues[i] <= 0;
            end
            for (i = 1; i <= NUM_PAIRS; i = i + 1) begin
                pipelineRegisters[i] <= 0;
            end
            for (i = 1; i < NUM_PAIRS; i = i + 1) begin
                pipelineRegsAdder[i] <= 0;
            end
            finalOutputReg <= 0;
        end else begin
            storedSignalValues[0] <= inputSignalValue;
            
            for (i = 1; i < NUM_PAIRS; i = i + 1) begin
                pipelineRegisters[i]  <= storedSignalValues[i-1];
                storedSignalValues[i] <= pipelineRegisters[i]; 
                pipelineRegsAdder[i]  <= adderValues[i-1];
            end

            pipelineRegisters[NUM_PAIRS] <= storedSignalValues[NUM_PAIRS-1];

            finalOutputReg <= shiftedOutput[TOTAL_BITS:0];
        end
    end

    always @(*) begin
        multipliedValues[0] = hValues[0] * (storedSignalValues[0] + pipelineRegisters[NUM_PAIRS]);
        adderValues[0]      = multipliedValues[0];

        for (i = 1; i < NUM_PAIRS; i = i + 1) begin
            multipliedValues[i] = hValues[i] * (storedSignalValues[i] + pipelineRegisters[NUM_PAIRS]);
            adderValues[i]      = pipelineRegsAdder[i] + multipliedValues[i]; 
        end
        
        preSaturatedShift = (adderValues[NUM_PAIRS-1] >>> FRACTION_BITS);
        
        if (preSaturatedShift >= MAX_VAL) begin
            shiftedOutput = MAX_VAL;
        end else if (preSaturatedShift <= MIN_VAL) begin
            shiftedOutput = MIN_VAL;
        end else begin
            shiftedOutput = preSaturatedShift;
        end
    end

    assign outputSignalValue = finalOutputReg;
endmodule