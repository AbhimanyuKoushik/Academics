`timescale 1ns/1ps

module adder4nand_tb;
    reg  [3:0] in1;
    reg  [3:0] in2;
    reg        carryin;
    wire [3:0] out;
    wire       carryout;

    real start_time;

    top_module dut (
        .in1(in1),
        .in2(in2),
        .carryin(carryin),
        .out(out),
        .carryout(carryout)
    );

    integer i, j, k;

    initial begin
        start_time = $realtime;

        $dumpfile("wave.vcd");
        $dumpvars(1, adder4nand_tb);

        in1     = 4'd2; 
        in2     = 4'd8; 
        carryin = 1'b0; 
        #5;
        $display("Time=%0t ns | Test1: %0d + %0d + %0d = %0d, cout=%b",
                 $time, in1, in2, carryin, out, carryout);

        in1     = 4'd10; 
        in2     = 4'd5; 
        carryin = 1'b1; 
        #10;
        $display("Time=%0t ns | Test2: %0d + %0d + %0d = %0d, cout=%b",
                 $time, in1, in2, carryin, out, carryout);

        in1     = 4'd2; 
        in2     = 4'd3; 
        carryin = 1'b1; 
        #15;
        $display("Time=%0t ns | Test3: %0d + %0d + %0d = %0d, cout=%b",
                 $time, in1, in2, carryin, out, carryout);

        in1     = 4'd15; 
        in2     = 4'd15; 
        carryin = 1'b1; 
        #10;
        $display("Time=%0t ns | Test4: %0d + %0d + %0d = %0d, cout=%b",
                 $time, in1, in2, carryin, out, carryout);
        
        $display("\nTotal simulation time: %0t ps", $realtime - start_time);

        $finish;
    end
endmodule