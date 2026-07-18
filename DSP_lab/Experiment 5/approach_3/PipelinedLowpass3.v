module PipelinedLowpass3 #(
    parameter integer INTEGER_BITS = 2,
    parameter integer FRACTION_BITS = 14,
    parameter integer NUM_TAPS = 100
) (
    input  wire clk,
    input  wire reset,
    input  wire signed [INTEGER_BITS+FRACTION_BITS : 0] inputSignalValue,
    
    output reg  signed [INTEGER_BITS+FRACTION_BITS : 0] outputSignalValue 
);
    localparam DATA_WIDTH   = INTEGER_BITS + FRACTION_BITS + 1;
    localparam PRODUCT_WIDTH = 2 * DATA_WIDTH;
    localparam GUARD_BITS   = $clog2(NUM_TAPS);
    localparam ACCUM_WIDTH  = PRODUCT_WIDTH + GUARD_BITS; 
    
    localparam signed [DATA_WIDTH-1:0] MAX_VAL =  (1 << (DATA_WIDTH-1)) - 1;
    localparam signed [DATA_WIDTH-1:0] MIN_VAL = -(1 << (DATA_WIDTH-1));     

    reg signed [DATA_WIDTH-1:0] hValues [0:NUM_TAPS-1];
    
    initial begin
        $readmemh("FilterCoeffs.mem", hValues);
    end

    wire signed [DATA_WIDTH-1:0] x_cascade [0:NUM_TAPS];
    wire signed [ACCUM_WIDTH-1:0] mac_cascade [0:NUM_TAPS];

    assign x_cascade[0] = inputSignalValue;
    assign mac_cascade[0] = 0;

    genvar i;
    generate
        for (i = 0; i < NUM_TAPS; i = i + 1) begin : tap
            MACPipeline #(
                .DATA_WIDTH(DATA_WIDTH),
                .ACCUM_WIDTH(ACCUM_WIDTH)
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

    wire signed [ACCUM_WIDTH-1:0] preSaturatedShift;
    assign preSaturatedShift = (mac_cascade[NUM_TAPS] >>> FRACTION_BITS);

    always @(posedge clk) begin
        if (reset) begin
            outputSignalValue <= 0;
        end else begin
            if (preSaturatedShift > MAX_VAL)
                outputSignalValue <= MAX_VAL;
            else if (preSaturatedShift < MIN_VAL)
                outputSignalValue <= MIN_VAL;
            else
                outputSignalValue <= preSaturatedShift[DATA_WIDTH-1:0];
        end
    end

endmodule

module MACPipeline #(
    parameter DATA_WIDTH = 17,
    parameter ACCUM_WIDTH = 41
) (
    input wire clk,
    input wire reset,
    
    input wire signed [DATA_WIDTH-1:0] hValue,
    input wire signed [DATA_WIDTH-1:0] xValue,
    input wire signed [ACCUM_WIDTH-1:0] prevAdderResult,

    output wire signed [DATA_WIDTH-1:0] storedValue,
    output wire signed [ACCUM_WIDTH-1:0] macStoredValue
);

    reg signed [DATA_WIDTH-1:0] storedSig;
    reg signed [DATA_WIDTH-1:0] pipelineReg;
    reg signed [ACCUM_WIDTH-1:0] pipeAdderReg;

    wire signed [PRODUCT_WIDTH-1:0] multiplierResult;
    localparam PRODUCT_WIDTH = 2 * DATA_WIDTH;

    wire signed [ACCUM_WIDTH-1:0] adderResult;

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