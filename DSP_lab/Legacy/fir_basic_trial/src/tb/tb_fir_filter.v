`timescale 1ns/1ps

module tb_fir_filter();

    // Parameters
    parameter DATA_WIDTH = 17;
    parameter NUM_TAPS = 100;

    // Testbench Signals
    reg clk;
    reg reset;
    reg signed [DATA_WIDTH-1:0] inputSignalValue;
    wire signed [DATA_WIDTH-1:0] outputSignalValue;
    wire outputReady;

    // Instantiate the Unit Under Test (UUT)
    fir_lowpass_direct #(
        .INTEGER_BITS(2),
        .FRACTION_BITS(14),
        .NUM_TAPS(NUM_TAPS)
    ) uut (
        .clk(clk),
        .reset(reset),
        .inputSignalValue(inputSignalValue),
        .outputSignalValue(outputSignalValue),
        .outputReady(outputReady)
    );

    // Clock Generation (50 MHz -> 20ns period)
    always #10 clk = ~clk;

    // Monitor Block: Triggers every time a new valid output is produced
    always @(posedge clk) begin
        if (outputReady) begin
            $display("Time: %0t ns | Output Ready! Value: %h (Hex) | %d (Dec)", $time, outputSignalValue, outputSignalValue);
        end
    end

    initial begin
        // Optional: Dump waves to view in GTKWave
        $dumpfile("fir_test.vcd");
        $dumpvars(0, tb_fir_filter);

        // Initialize Signals
        clk = 0;
        reset = 1;
        inputSignalValue = 0;

        // Hold reset for 100ns
        #100;
        reset = 0;
        
        // Feed in a continuous "Step" input (Value = 1.0 in 2.14 fixed point)
        // 1.0 * 2^14 = 16384 (0x4000)
        #20;
        inputSignalValue = 17'h04000;

        // Since it takes 100 clock cycles (2000ns) to complete one MAC cycle,
        // we wait 25,000ns to allow the filter to produce roughly 12 outputs.
        #25000;
        
        $display("Simulation Finished.");
        $finish; // Terminates the vvp process completely
    end

endmodule