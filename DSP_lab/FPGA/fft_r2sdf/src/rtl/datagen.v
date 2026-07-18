module datagen (
    input  wire        clk,
    input  wire        reset,
    output wire [10:0] signal_out
);

    // 5-bit counter to address exactly 32 samples (0 to 31)
    reg [4:0] address;

    always @(posedge clk) begin
        if (reset) begin
            address <= 5'd0;
        end else begin
            // Unconditional increment; naturally rolls over at 31
            address <= address + 5'd1;
        end
    end

    // The ROM IP generated in Quartus (Must be updated to 5-bit address, 11-bit output)
    datagen_rom u0 (
        .address (address),
        .clock   (clk),
        .q       (signal_out)
    );

endmodule