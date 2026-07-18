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
    localparam ACCUM_BITS = 2 * TOTAL_BITS + 1; 
    
    localparam signed [ACCUM_BITS:0] MAX_VAL =  (1 << TOTAL_BITS) - 1;
    localparam signed [ACCUM_BITS:0] MIN_VAL = -(1 << TOTAL_BITS);     

    reg signed [TOTAL_BITS:0] hValues [0:NUM_TAPS-1];
    
    initial begin
        $readmemh("FilterCoeffs.mem", hValues);
    end

    wire signed [TOTAL_BITS:0] x_cascade [0:NUM_TAPS];
    wire signed [ACCUM_BITS:0] mac_cascade [0:NUM_TAPS];

    assign x_cascade[0] = inputSignalValue;
    assign mac_cascade[0] = 0;

    genvar i;
    generate
        for (i = 0; i < NUM_TAPS; i = i + 1) begin : tap
            MACPipeline #(
                .INTEGER_BITS(INTEGER_BITS),
                .FRACTION_BITS(FRACTION_BITS)
            ) mac_inst (
                .clk(clk),
                .reset(reset),
                .hValue(hValues[i]),
                .xValue(x_cascade[i]),
                .prevAdderResult(mac_cascade[i]),
                .storedValue(x_cascade[i+1]),
                .macStoredValue(mac_cascade[i+1])
            );
        end
    endgenerate

    wire signed [ACCUM_BITS:0] preSaturatedShift;
    assign preSaturatedShift = (mac_cascade[NUM_TAPS] >>> FRACTION_BITS);

    reg signed [TOTAL_BITS:0] outReg;
    always @(*) begin
        if (preSaturatedShift > MAX_VAL)
            outReg = MAX_VAL[TOTAL_BITS:0];
        else if (preSaturatedShift < MIN_VAL)
            outReg = MIN_VAL[TOTAL_BITS:0];
        else
            outReg = preSaturatedShift[TOTAL_BITS:0];
    end

    assign outputSignalValue = outReg;

endmodule


module MACPipeline #(
    parameter INTEGER_BITS = 2,
    parameter FRACTION_BITS = 14
) (
    input wire clk,
    input wire reset,
    
    input wire signed [(INTEGER_BITS+FRACTION_BITS):0] hValue,
    input wire signed [(INTEGER_BITS+FRACTION_BITS):0] xValue,
    input wire signed [2*(INTEGER_BITS+FRACTION_BITS)+1:0] prevAdderResult,

    output wire signed [(INTEGER_BITS+FRACTION_BITS):0] storedValue,
    output wire signed [2*(INTEGER_BITS+FRACTION_BITS)+1:0] macStoredValue
);

    localparam TOTAL_BITS = INTEGER_BITS+FRACTION_BITS;
    localparam ACCUM_BITS = 2*TOTAL_BITS + 1;

    reg signed [TOTAL_BITS:0] storedSig;
    reg signed [TOTAL_BITS:0] pipelineReg;
    reg signed [ACCUM_BITS:0] pipeAdderReg;

    wire signed [ACCUM_BITS:0] multiplierResult;
    wire signed [ACCUM_BITS:0] adderResult;

    assign multiplierResult = hValue * storedSig;
    assign adderResult = multiplierResult + prevAdderResult;

    always @(posedge clk) begin
        if (reset) begin
            storedSig    <= 0;
            pipelineReg  <= 0;
            pipeAdderReg <= 0;
        end
        
        else begin
            storedSig    <= xValue;          
            pipelineReg  <= storedSig;       
            pipeAdderReg <= adderResult;  
        end
    end

    assign storedValue = pipelineReg;
    assign macStoredValue = pipeAdderReg;
endmodule