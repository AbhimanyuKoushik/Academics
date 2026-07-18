module datagen (
    input  wire        clk,
    input  wire        reset,
    input  wire        next_sample_en, // Connected to filter's outputReady
    output wire [16:0] signal_out
);

    reg [9:0] address;

    // Internal address counter hidden from the top level
    always @(posedge clk) begin
        if (reset) begin
            address <= 10'd0;
        end else if (next_sample_en) begin
            if (address == 10'd999)
                address <= 10'd0;
            else
                address <= address + 10'd1;
        end
    end

    // The ROM IP you generated in Quartus
    datagen_rom u0 (
        .address (address),
        .clock   (clk),
        .q       (signal_out)
    );

endmodule