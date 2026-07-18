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
    reg simActive;

    LowpassFilter #(
        .INTEGER_BITS(INTEGER_BITS),
        .FRACTION_BITS(FRACTION_BITS),
        .NUM_TAPS(NUM_TAPS)
    ) dut (
        .clk(clk),
        .reset(reset),
        .inputSignalValue(inputSignalValue),
        .outputSignalValue(outputSignalValue)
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
            @(negedge clk);
            
            reset = 0;
            simActive = 1;

            while (!$feof(fileIn)) begin
                @(negedge clk);
                scanStatus = $fscanf(fileIn, "%h\n", inputSignalValue);
            end

            inputSignalValue = 0;
            repeat(NUM_TAPS + 5) @(negedge clk);

            simActive = 0;
            
            $fclose(fileIn);
            $fclose(fileOut);
        end
    endtask

    initial begin
        simActive = 0;
        
        fileIn = $fopen("../sig_950.dat", "r");
        fileOut = $fopen("./sig_950_out.dat", "w");
        process_signal();

        fileIn = $fopen("../sig_1100.dat", "r");
        fileOut = $fopen("./sig_1100_out.dat", "w");
        process_signal();

        fileIn = $fopen("../sig_2000.dat", "r");
        fileOut = $fopen("./sig_2000_out.dat", "w");
        process_signal();
        
        $finish;
    end

    always @(negedge clk) begin
        if (!reset && simActive && fileOut != 0) begin
            $fdisplay(fileOut, "%05x", outputSignalValue);
        end
    end

endmodule