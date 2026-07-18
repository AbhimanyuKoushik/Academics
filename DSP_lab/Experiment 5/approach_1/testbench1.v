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
    reg simActive;

    PipelinedLowpass1 #(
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
        begin
            inputSignalValue = 0;
            reset = 1;
            
            @(negedge clk);
            
            reset = 0;
            simActive = 1;
            
            scanStatus = $fscanf(fileIn, "%h", inputSignalValue);

            while (scanStatus == 1) begin
                @(negedge clk);
                if (outputReady) begin
                    scanStatus = $fscanf(fileIn, "%h", inputSignalValue);
                    
                    if (scanStatus != 1) begin
                        inputSignalValue = 0; 
                    end
                end
            end

            for (integer f = 0; f < NUM_TAPS; f = f + 1) begin
                @(negedge clk);
                while (!outputReady) @(negedge clk);
            end
            @(negedge clk);

            simActive = 0;
            
            $fclose(fileIn);
            $fclose(fileOut);
        end
    endtask

    initial begin
        simActive = 0;
        
        fileIn  = $fopen("sig_950.dat", "r");
        fileOut = $fopen("approach_1/sig_950_out.dat", "w");
        if (fileIn == 0) begin $display("Error reading sig_950.dat"); $stop; end
        process_signal();

        fileIn  = $fopen("sig_1100.dat", "r"); 
        fileOut = $fopen("approach_1/sig_1100_out.dat", "w");
        if (fileIn == 0) begin $display("Error reading sig_1100.dat"); $stop; end
        process_signal();
        
        fileIn  = $fopen("sig_2000.dat", "r"); 
        fileOut = $fopen("approach_1/sig_2000_out.dat", "w");
        if (fileIn == 0) begin $display("Error reading sig_2000.dat"); $stop; end
        process_signal();
        
        $finish;
    end

    always @(negedge clk) begin
        if (!reset && simActive && outputReady && fileOut != 0) begin
            $fdisplay(fileOut, "%05x", outputSignalValue);
        end
    end
endmodule