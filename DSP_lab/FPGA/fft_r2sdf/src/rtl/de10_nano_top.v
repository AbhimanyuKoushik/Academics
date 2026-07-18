module de10_nano_top (
    input wire FPGA_CLK1_50,
    input wire [1:0] KEY
);

    wire clk = FPGA_CLK1_50;
    wire reset = ~KEY[0]; 
    
    // --- SYNCHRONIZATION FIX ---
    // Delay the FFT reset by 1 clock cycle to absorb ROM read latency
    reg reset_delayed;
    always @(posedge clk) begin
        reset_delayed <= reset;
    end
    // ---------------------------
    
    (* keep *) wire [10:0] test_signal;
    (* keep *) wire [10:0] fft_real_out;
    (* keep *) wire [10:0] fft_imag_out;
    (* keep *) wire        fft_done;

    // Instantiate the continuous data generator (Starts instantly)
    datagen u_source (
        .clk            (clk),
        .reset          (reset),
        .signal_out     (test_signal)
    );

    // Instantiate the R2SDF FFT Pipeline (Starts 1 cycle later)
    r2sdf #(
        .INTEGER_BITS(6),
        .FRACTION_BITS(4),
        .LOG2_NUM_POINTS(3)
    ) u_fft (
        .clk         (clk),
        .reset       (reset_delayed), // <-- Apply delayed reset here
        .signal_real (test_signal),
        .signal_imag (11'd0), 
        
        .fft_real    (fft_real_out),
        .fft_imag    (fft_imag_out),
        .fft_done    (fft_done)
    );

endmodule