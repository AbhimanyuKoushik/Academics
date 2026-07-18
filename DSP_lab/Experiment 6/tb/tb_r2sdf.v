`timescale 1ns / 1ps

module tb_r2sdf;
    parameter INTEGER_BITS = 3;
    parameter FRACTION_BITS = 4;
    parameter LOG2_NUM_POINTS = 3; // Ensure this matches log2(N) in yaml

    localparam TOTAL_BITS = INTEGER_BITS + FRACTION_BITS + 1;
    localparam N = 1 << LOG2_NUM_POINTS;
    localparam NUM_FRAMES = 3;

    reg clk;
    reg reset;
    reg signed [TOTAL_BITS-1:0] signal_real;
    reg signed [TOTAL_BITS-1:0] signal_imag;

    wire signed [TOTAL_BITS-1:0] fft_real;
    wire signed [TOTAL_BITS-1:0] fft_imag;
    wire fft_done;

    // Memory arrays for File I/O
    reg [2*TOTAL_BITS-1:0] in_memory [0:(N*NUM_FRAMES)-1];
    integer out_file;

    r2sdf #(
        .INTEGER_BITS(INTEGER_BITS),
        .FRACTION_BITS(FRACTION_BITS),
        .LOG2_NUM_POINTS(LOG2_NUM_POINTS)
    ) dut (
        .clk(clk),
        .reset(reset),
        .signal_real(signal_real),
        .signal_imag(signal_imag),
        .fft_real(fft_real),
        .fft_imag(fft_imag),
        .fft_done(fft_done)
    );

    always #5 clk = ~clk;
    integer i;

    initial begin
        $readmemh("data/signal.dat", in_memory);
        out_file = $fopen("data/result.dat", "w");
        
        clk = 0;
        reset = 1;
        signal_real = 0;
        signal_imag = 0;

        #20;
        @(negedge clk);
        reset = 0; // Release reset once and never touch it again

        // Feed x(0) immediately so it aligns perfectly with counter == 0
        signal_real = in_memory[0][TOTAL_BITS-1:0];
        signal_imag = in_memory[0][2*TOTAL_BITS-1:TOTAL_BITS];

        // Stream the remaining N*NUM_FRAMES - 1 samples continuously
        for(i = 1; i < N * NUM_FRAMES; i = i + 1) begin
            @(negedge clk);
            signal_real = in_memory[i][TOTAL_BITS-1:0];
            signal_imag = in_memory[i][2*TOTAL_BITS-1:TOTAL_BITS];
        end

        // Wait to drain pipeline latency and flush the final frame from the reorder buffer
        for(i = 0; i < N * 3; i = i + 1) begin
            @(negedge clk);
            signal_real = 0;
            signal_imag = 0;
        end

        $fclose(out_file);
        $finish;
    end

    // Capture valid hardware output to file
    always @(posedge clk) begin
        if (!reset && fft_done) begin
            // Write to file padded automatically by Verilog
            $fdisplay(out_file, "%h", {fft_imag, fft_real});
        end
    end
endmodule
