module de10_nano_top (
    input  wire FPGA_CLK1_50, // PIN_V11
    output wire LED_DUMMY     // PIN_W15
);

    // 1. Address Generation
    reg  [7:0] counter = 8'd0;
    wire [7:0] addr_a;
    wire [7:0] addr_b;

    always @(posedge FPGA_CLK1_50) begin
        counter <= counter + 1'b1;
    end

    assign addr_a = counter;
    assign addr_b = counter + 8'd64; // 90-degree phase shift

    // 2. Memory Signals (marked to prevent optimization)
    (* keep *) wire [16:0] rom_data_a;
    (* keep *) wire [16:0] rom_data_b;

    // 3. Instantiate Dual-Port ROM
    dual_port_rom input_storage (
        .address_a (addr_a),
        .address_b (addr_b),
        .clock     (FPGA_CLK1_50),
        .q_a       (rom_data_a),
        .q_b       (rom_data_b)
    );

    // 4. Adder Output Signals
    (* keep *) wire [16:0] sum_out;
    (* keep *) wire carry_out;

    // 5. Instantiate Fixed-Point Adder
    fixedPointAdderSubtractor #(
        .INTEGER_BITS(3),
        .FRACTION_BITS(14)
    ) dut (
        .subtract(1'b0),          // Hardcoded to addition
        .carryIn(1'b0),
        .in1(rom_data_a),         // Sine wave
        .in2(rom_data_b),         // Cosine wave
        .out(sum_out),
        .carryOut(carry_out)
    );

    // 6. Dummy Output Reduction
    assign LED_DUMMY = ^sum_out ^ carry_out ^ (^rom_data_a) ^ (^rom_data_b);

endmodule