`timescale 1ns / 1ps

module TbFilter3;
    localparam INTEGER_BITS = 2;
    localparam FRACTION_BITS = 14;
    localparam TOTAL_BITS = INTEGER_BITS + FRACTION_BITS;
    localparam NUM_TAPS = 100;

    reg clk;
    reg reset;
    reg signed [TOTAL_BITS : 0] inputSignalValue;
    
    wire signed [TOTAL_BITS : 0] outputSignalValue;

    integer fileIn;
    integer fileOut;
    integer scanStatus;
    integer flush_idx;
    reg simActive;

    // DUT Instantiation (outputReady removed)
    LowpassFilter3 #(
        .INTEGER_BITS(INTEGER_BITS),
        .FRACTION_BITS(FRACTION_BITS),
        .NUM_TAPS(NUM_TAPS)
    ) dut (
        .clk(clk),
        .reset(reset),
        .inputSignalValue(inputSignalValue),
        .outputSignalValue(outputSignalValue)
    );

    // Clock Generation
    initial begin
        clk = 0;
        forever #50000 clk = ~clk;
    end

    // File Processing Task 
    task process_signal;
        input [8*128:1] inFile;  
        input [8*128:1] outFile;
        begin
            fileIn = $fopen(inFile, "r");
            if (fileIn == 0) begin
                $display("FATAL ERROR: Failed to open input file: %0s", inFile);
                $finish;
            end
            
            fileOut = $fopen(outFile, "w");
            if (fileOut == 0) begin
                $display("FATAL ERROR: Failed to open output file: %0s", outFile);
                $finish;
            end

            inputSignalValue = 0;
            reset = 1;
            @(negedge clk); 
            @(negedge clk);
            
            reset = 0;
            simActive = 1;

            // Pre-fetch first sample
            if (!$feof(fileIn)) begin
                scanStatus = $fscanf(fileIn, "%h\n", inputSignalValue);
            end

            // 1. Main Continuous Streaming Loop (1 sample per clock)
            while (!$feof(fileIn)) begin
                @(negedge clk);
                scanStatus = $fscanf(fileIn, "%h\n", inputSignalValue);
            end

            // 2. Latch the final sample (x[999])
            @(negedge clk);
            
            // 3. Clamp to 0 and flush the M-1 tail
            inputSignalValue = 0; 
            for (flush_idx = 0; flush_idx < NUM_TAPS; flush_idx = flush_idx + 1) begin
                @(negedge clk);
            end

            simActive = 0;
            $fclose(fileIn);
            $fclose(fileOut);
        end
    endtask

    // Main Test Sequence
    initial begin
        simActive = 0;
        
        process_signal("sig_950.dat", "approach_3/sig_950_out.dat");
        process_signal("sig_1100.dat", "approach_3/sig_1100_out.dat");
        process_signal("sig_2000.dat", "approach_3/sig_2000_out.dat");
        
        $display("Simulation Complete.");
        $finish;
    end

    // Independent Monitor: Writes exactly 1100 times (1 dummy + 1099 tail)
    always @(negedge clk) begin
        if (!reset && simActive && fileOut != 0) begin
            $fdisplay(fileOut, "%05x", outputSignalValue);
        end
    end

endmodule
