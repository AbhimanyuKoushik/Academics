`timescale 1ns / 1ps

module tb_butterfly;
    parameter INTEGER_BITS = 3;
    parameter FRACTION_BITS = 4;
    localparam W = INTEGER_BITS + FRACTION_BITS + 1;
    localparam SCALE = 2.0 ** FRACTION_BITS;

    reg signed [W-1:0] in1_r, in1_i, in2_r, in2_i;
    wire signed [W-1:0] out1_r, out1_i, out2_r, out2_i;

    real disp_in1_r, disp_in1_i, disp_in2_r, disp_in2_i;
    real disp_out1_r, disp_out1_i, disp_out2_r, disp_out2_i;

    butterfly #(
        .INTEGER_BITS(INTEGER_BITS),
        .FRACTION_BITS(FRACTION_BITS)
    ) dut (
        .in1_real(in1_r), .in1_imag(in1_i),
        .in2_real(in2_r), .in2_imag(in2_i),
        .out_add_real(out1_r), .out_add_imag(out1_i),
        .out_diff_real(out2_r), .out_diff_imag(out2_i)
    );

    always @(*) begin
        disp_in1_r = $itor(in1_r) / SCALE;
        disp_in1_i = $itor(in1_i) / SCALE;
        disp_in2_r = $itor(in2_r) / SCALE;
        disp_in2_i = $itor(in2_i) / SCALE;
        disp_out1_r = $itor(out1_r) / SCALE;
        disp_out1_i = $itor(out1_i) / SCALE;
        disp_out2_r = $itor(out2_r) / SCALE;
        disp_out2_i = $itor(out2_i) / SCALE;
    end

    initial begin
        $display("===============================================================================");
        $display("Time | In1 (Real, Imag) | In2 (Real, Imag) | Out1 (Sum)       | Out2 (Diff)");
        $display("===============================================================================");
        $monitor("%0t    | %f, %f | %f, %f | %f, %f | %f, %f", $time,
                 disp_in1_r, disp_in1_i, disp_in2_r, disp_in2_i,
                 disp_out1_r, disp_out1_i, disp_out2_r, disp_out2_i);

        // Test Vector 1
        in1_r = $rtoi(2.0 * SCALE); in1_i = $rtoi(1.0 * SCALE);
        in2_r = $rtoi(1.0 * SCALE); in2_i = $rtoi(-1.5 * SCALE);
        #10;
        
        // Test Vector 2
        in1_r = $rtoi(-1.0 * SCALE); in1_i = $rtoi(2.5 * SCALE);
        in2_r = $rtoi(2.0 * SCALE);  in2_i = $rtoi(1.5 * SCALE);
        #10;

        $finish;
    end
endmodule