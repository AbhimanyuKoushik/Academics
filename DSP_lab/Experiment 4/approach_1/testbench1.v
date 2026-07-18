`timescale 1ns / 1ps

module TbFilter1;
    localparam INTEGER_BITS = 2;
    localparam FRACTION_BITS = 14;
    localparam TOTAL_BITS = INTEGER_BITS + FRACTION_BITS;
    localparam NUM_TAPS = 100;

    reg clk;
    reg reset;
    reg signed [TOTAL_BITS : 0] inputSignalValue;
    
    wire signed [TOTAL_BITS : 0] outputSignalValue;
    wire outputReady;

    integer fileIn;
    integer fileOut;
    integer scanStatus;
    integer flush_idx;
    reg simActive;

    LowpassFilter1 #(
        .INTEGER_BITS(INTEGER_BITS),
        .FRACTION_BITS(FRACTION_BITS),
        .NUM_TAPS(NUM_TAPS)
    ) dut (
        .clk(clk),
        .reset(reset),
        .inputSignalValue(inputSignalValue),
        .outputSignalValue(outputSignalValue),
        .outputReady(outputReady) 
    );

    initial begin
        clk = 0;
        forever #50000 clk = ~clk;
    end

    task process_signal;
        input [8*128:1] inFile;  
        input [8*128:1] outFile;
        begin
            fileIn = $fopen(inFile, "r");
            if (fileIn == 0) begin
                $display("FATAL ERROR: Failed to open input file.");
                $finish;
            end
            
            fileOut = $fopen(outFile, "w");
            if (fileOut == 0) begin
                $display("FATAL ERROR: Failed to open output file.");
                $finish;
            end

            inputSignalValue = 0;
            reset = 1;
            @(negedge clk); 
            @(negedge clk);
            
            reset = 0;
            simActive = 1;

            if (!$feof(fileIn)) begin
                scanStatus = $fscanf(fileIn, "%h\n", inputSignalValue);
            end

            // Main continuous convolution loop
            while (!$feof(fileIn)) begin
                @(negedge clk);
                if (outputReady) begin
                    scanStatus = $fscanf(fileIn, "%h\n", inputSignalValue);
                end
            end

            // BUG FIX: Step off current high pulse, wait for final sample to process
            @(negedge clk);
            while (!outputReady) begin
                @(negedge clk);
            end
            
            // Now clamp to 0 for the tail flush
            inputSignalValue = 0; 

            for (flush_idx = 0; flush_idx < NUM_TAPS; flush_idx = flush_idx + 1) begin
                @(negedge clk);
                while (!outputReady) begin
                    @(negedge clk);
                end
            end
            @(negedge clk);

            simActive = 0;
            $fclose(fileIn);
            $fclose(fileOut);
        end
    endtask

    initial begin
        simActive = 0;
        process_signal("sig_950.dat", "approach_1/sig_950_out.dat");
        process_signal("sig_1100.dat", "approach_1/sig_1100_out.dat");
        process_signal("sig_2000.dat", "approach_1/sig_2000_out.dat");
        
        $display("Simulation Complete.");
        $finish;
    end

    // Independent Monitor captures exactly N + M - 1 valid pulses
    always @(negedge clk) begin
        if (!reset && simActive && outputReady && fileOut != 0) begin
            $fdisplay(fileOut, "%05x", outputSignalValue);
        end
    end

endmodule
