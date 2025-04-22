`timescale 1ns/1ps

module nandgate (input in1, input in2, output out);
    assign out = ~(in1 & in2);
endmodule

module top_module ( input  wire [3:0] in1, input  wire [3:0] in2, input  wire carryin,
    output wire [3:0] out, output wire carryout);
    
    wire [4:0] tempcarryout;
    assign tempcarryout[0] = carryin;

    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin : adderloop
            adder1 addonebit(in1[i], in2[i], tempcarryout[i], out[i], tempcarryout[i+1]);
        end
    endgenerate

    assign carryout = tempcarryout[4];

endmodule

module adder1 ( input in1, input in2, input carryin,
        output out, output carryout);  
    wire a,b,c,d,e,f,g;
    wire a0, b0, c0, d0, e0, f0, g0;
    wire out0, carryout0;

    nandgate nand1(in1, in2, a0);
    assign #1 a = a0;
    nandgate nand2(in1, a, b0);
    nandgate nand3(in2, a, c0);
    assign #1 b = b0;
    assign c = c0;
    nandgate nand4(b, c, d0);
    assign #1 d = d0;
    nandgate nand5(carryin, d, e0);
    assign #1 e = e0;
    nandgate nand6(d, e, f0);
    nandgate nand7(carryin, e, g0);
    nandgate nand9(a0, e0, carryout0);
    assign #1 f = f0;
    assign g = g0;
    assign carryout = carryout0;
    nandgate nand8(f0, g0, out0);
    assign #1 out = out0;
endmodule
