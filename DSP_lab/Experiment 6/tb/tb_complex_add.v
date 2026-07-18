`timescale 1ns / 1ps

module tb_complex_add;
    parameter INTEGER_BITS = 3;
    parameter FRACTION_BITS = 4;
    localparam W = INTEGER_BITS + FRACTION_BITS + 1;
    localparam SCALE = 2.0 ** FRACTION_BITS;

    reg signed [W-1:0] in1_r, in1_i, in2_r, in2_i;
    wire signed [W-1:0] out_r, out_i;

    real disp_in1_r, disp_in1_i, disp_in2_r, disp_in2_i, disp_out_r, disp_out_i;

    complex_add #(
        .INTEGER_BITS(INTEGER_BITS),
        .FRACTION_BITS(FRACTION_BITS)
    ) dut (
        .in1_real(in1_r), .in1_imag(in1_i),
        .in2_real(in2_r), .in2_imag(in2_i),
        .out_real(out_r), .out_imag(out_i)
    );

    always @(*) begin
        disp_in1_r = $itor(in1_r) / SCALE;
        disp_in1_i = $itor(in1_i) / SCALE;
        disp_in2_r = $itor(in2_r) / SCALE;
        disp_in2_i = $itor(in2_i) / SCALE;
        disp_out_r = $itor(out_r) / SCALE;
        disp_out_i = $itor(out_i) / SCALE;
    end

    initial begin
        $display("===============================================================");
        $display("Time | In1 (Real, Imag) | In2 (Real, Imag) | Out (Real, Imag)");
        $display("===============================================================");
        
        // Now passing only simple signals
        $monitor("%0t    | %f, %f | %f, %f | %f, %f", $time,
                 disp_in1_r, disp_in1_i, disp_in2_r, disp_in2_i, disp_out_r, disp_out_i);

        // Test Vector 1
        in1_r = $rtoi(1.5 * SCALE); in1_i = $rtoi(0.5 * SCALE);
        in2_r = $rtoi(2.0 * SCALE); in2_i = $rtoi(-1.0 * SCALE);
        #10;
        
        // Test Vector 2
        in1_r = $rtoi(-3.0 * SCALE); in1_i = $rtoi(-2.5 * SCALE);
        in2_r = $rtoi(1.25 * SCALE); in2_i = $rtoi(3.0 * SCALE);
        #10;

        $finish;
    end
endmodule