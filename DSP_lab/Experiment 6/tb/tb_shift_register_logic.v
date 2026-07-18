`timescale 1ns / 1ps

module tb_shift_register_logic;

    parameter DEPTH = 3;
    parameter WIDTH = 17;

    reg clk;
    reg reset;
    reg signed [(WIDTH-1):0] in_val;
    
    wire signed [(WIDTH-1):0] out_val;

    shift_register_logic #(
        .DEPTH(DEPTH),
        .WIDTH(WIDTH)
    ) dut (
        .reset(reset),
        .clk(clk),
        .in_val(in_val),
        .out_val(out_val)
    );

    always #5 clk = ~clk;

    initial begin
        $display("=================================");
        $display("Time | rst | in_val | out_val");
        $display("=================================");
        $monitor("%04t |  %b  |   %4d |   %4d", $time, reset, in_val, out_val);

        clk = 0;
        in_val = 0;
        reset = 1;
        
        #20;
        @(negedge clk) reset = 0;

        @(negedge clk) in_val = 15;
        @(negedge clk) in_val = 25;
        @(negedge clk) in_val = 35;
        @(negedge clk) in_val = 45;
        @(negedge clk) in_val = 55;
        @(negedge clk) in_val = 65;
        
        @(negedge clk) in_val = 0;
        
        #(DEPTH * 10 + 20);

        $finish;
    end

endmodule