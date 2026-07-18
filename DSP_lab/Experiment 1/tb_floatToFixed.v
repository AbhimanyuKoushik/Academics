`timescale 1ns / 1ps

module tb_saveFiles;

    localparam real f  = 1000.0;  
    localparam real Fs = 48000.0; 
    localparam integer numSamples = 48000;
    real PI = 3.14159265358979323846;

    reg [63:0] floatingValue;
    
    wire [15:0] out_Q2_14;
    wire [15:0] out_Q4_12;
    wire [11:0] out_Q8_4;

    floatToFixed #(.integerBits(2), .fractionBits(14), .floatBits(64)) uut_Q2_14 (
        .floatingValue(floatingValue), .fixedPointValue(out_Q2_14)
    );

    floatToFixed #(.integerBits(4), .fractionBits(12), .floatBits(64)) uut_Q4_12 (
        .floatingValue(floatingValue), .fixedPointValue(out_Q4_12)
    );

    floatToFixed #(.integerBits(8), .fractionBits(4), .floatBits(64)) uut_Q8_4 (
        .floatingValue(floatingValue), .fixedPointValue(out_Q8_4)
    );

    real t;
    real realInput;
    
    real real_Q2_14, error_Q2_14;
    real real_Q4_12, error_Q4_12;
    real real_Q8_4,  error_Q8_4;

    integer i;
    integer fd1, fd2, fd3;

    initial begin
        fd1 = $fopen("data_Q2_14.csv", "w");
        fd2 = $fopen("data_Q4_12.csv", "w");
        fd3 = $fopen("data_Q8_4.csv",  "w");

        $fwrite(fd1, "Time,Original,Quantized,Error\n");
        $fwrite(fd2, "Time,Original,Quantized,Error\n");
        $fwrite(fd3, "Time,Original,Quantized,Error\n");

        $display("Generating data for 3 files...");

        for (i = 0; i < numSamples; i = i + 1) begin
            t = i / Fs;
            realInput = 2.0 * $sin(2.0 * PI * f * t);
            floatingValue = $realtobits(realInput);
            #10;            

            real_Q2_14 = $signed(out_Q2_14) / 16384.0;
            error_Q2_14 = realInput - real_Q2_14;
            $fwrite(fd1, "%0.8f,%0.8f,%0.8f,%0.8f\n", t, realInput, real_Q2_14, error_Q2_14);

            real_Q4_12 = $signed(out_Q4_12) / 4096.0;
            error_Q4_12 = realInput - real_Q4_12;
            $fwrite(fd2, "%0.8f,%0.8f,%0.8f,%0.8f\n", t, realInput, real_Q4_12, error_Q4_12);
            
            real_Q8_4 = $signed(out_Q8_4) / 16.0;
            error_Q8_4 = realInput - real_Q8_4;
            $fwrite(fd3, "%0.8f,%0.8f,%0.8f,%0.8f\n", t, realInput, real_Q8_4, error_Q8_4);
        end

        $fclose(fd1);
        $fclose(fd2);
        $fclose(fd3);
        $display("Done. Files created: data_Q2_14.csv, data_Q4_12.csv, data_Q8_4.csv");
        $finish;
    end
endmodule
