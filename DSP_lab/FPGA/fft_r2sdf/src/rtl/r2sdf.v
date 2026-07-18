module r2sdf #(
    parameter INTEGER_BITS = 6,
    parameter FRACTION_BITS = 4,
    parameter LOG2_NUM_POINTS = 3
) (
    input wire clk,
    input wire reset,

    input wire signed [(INTEGER_BITS+FRACTION_BITS):0] signal_real,
    input wire signed [(INTEGER_BITS+FRACTION_BITS):0] signal_imag,

    output wire signed [(INTEGER_BITS+FRACTION_BITS):0] fft_real,
    output wire signed [(INTEGER_BITS+FRACTION_BITS):0] fft_imag,

    output wire fft_done
);
    localparam NUM_STAGES = LOG2_NUM_POINTS;
    localparam COUNTER_BITS = NUM_STAGES;
    localparam TOTAL_BITS = INTEGER_BITS + FRACTION_BITS + 1;

    wire [(COUNTER_BITS-1):0] counter_bits;
    wire [(TOTAL_BITS-1):0] decimator_outputs_real [NUM_STAGES:0];
    wire [(TOTAL_BITS-1):0] decimator_outputs_imag [NUM_STAGES:0];

    assign decimator_outputs_real[0] = signal_real;
    assign decimator_outputs_imag[0] = signal_imag;

    counter #(
        .COUNTER_BITS(COUNTER_BITS)
    ) counter_1 (
        .clk(clk),
        .reset(reset),
        
        .counter_val(counter_bits)
    );

    genvar i;
    generate
        for(i = 1; i <= NUM_STAGES; i = i+1) begin: stage_loop
            decimator #(
                .INTEGER_BITS(INTEGER_BITS),
                .FRACTION_BITS(FRACTION_BITS),
                .STAGE_BACKWARD(NUM_STAGES - i),
                .MAX_STAGES(NUM_STAGES)
            ) decimators (
                .clk(clk),
                .reset(reset),
                .counter_bits(counter_bits),
                
                .in_val_real(decimator_outputs_real[i-1]),
                .in_val_imag(decimator_outputs_imag[i-1]),

                .out_val_real(decimator_outputs_real[i]),
                .out_val_imag(decimator_outputs_imag[i])
            );
        end
    endgenerate

    reg pipeline_valid;

    always @(posedge clk) begin
        if (reset) begin
            pipeline_valid <= 0;
        end else if (counter_bits == ((1 << COUNTER_BITS) - 1)) begin
            pipeline_valid <= 1; 
        end
    end

    reorder_buffer #(
        .DATA_WIDTH(TOTAL_BITS),
        .LOG2_N(NUM_STAGES)
    ) reorder_inst (
        .clk(clk),
        .reset(reset),
        .write_en(pipeline_valid | (counter_bits == ((1 << COUNTER_BITS) - 1))),
        
        .in_real(decimator_outputs_real[NUM_STAGES]),
        .in_imag(decimator_outputs_imag[NUM_STAGES]),
        
        .out_real(fft_real),
        .out_imag(fft_imag),
        .out_valid(fft_done)
    );

endmodule