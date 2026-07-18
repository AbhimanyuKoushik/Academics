`timescale 1ns/1ps

module tb_adder;
    localparam INTEGER_BITS  = 6;
    localparam FRACTION_BITS = 26;
    localparam NUM_SAMPLES   = 240;
    localparam FIXED_BITS    = INTEGER_BITS + FRACTION_BITS;
    localparam FLOAT_BITS    = 64;

    reg [FLOAT_BITS-1:0] value_1;
    reg [FLOAT_BITS-1:0] value_2;

    wire [FIXED_BITS-1:0] input_1;
    wire [FIXED_BITS-1:0] input_2;

    wire [FIXED_BITS-1:0] out_add_wire;
    wire [FIXED_BITS-1:0] out_sub_wire;
    wire [2*FIXED_BITS-1:0] out_mul_wire;
 
    wire carryOutWire;
    reg carryInReg;

    integer fd1, fd2, fd3;
    integer scan_count;
    
    reg [8191:0] line_buffer;

    real t1, o1, q1, e1;
    real t2, o2, q2, e2;
    real real_sum;
    real real_sub;
    real real_mul;

    floatToFixed #(
        .integerBits(INTEGER_BITS),
        .fractionBits(FRACTION_BITS),
        .floatBits(FLOAT_BITS)
    ) converter1 (
        .floatingValue(value_1),
        .fixedPointValue(input_1)
    );

    floatToFixed #(
        .integerBits(INTEGER_BITS),
        .fractionBits(FRACTION_BITS),
        .floatBits(FLOAT_BITS)
    ) converter2 (
        .floatingValue(value_2),
        .fixedPointValue(input_2)
    );

    fixedPointAdderSubtractor #(
        .INTEGER_BITS(INTEGER_BITS),
        .FRACTION_BITS(FRACTION_BITS)
    ) Adder (
        .subtract(1'b0),
        .carryIn(carryInReg),
        .in1(input_1),
        .in2(input_2),
        .out(out_add_wire),    
        .carryOut(carryOutWire)  
    );
    
    fixedPointAdderSubtractor #(
        .INTEGER_BITS(INTEGER_BITS),
        .FRACTION_BITS(FRACTION_BITS)
    ) Subtractor (
        .subtract(1'b1),
        .carryIn(carryInReg),
        .in1(input_1),
        .in2(input_2),
        .out(out_sub_wire),    
        .carryOut(carryOutWire)  
    );

    fixedPointMultiplier #(
        .INTEGER_BITS(INTEGER_BITS),
        .FRACTION_BITS(FRACTION_BITS)
    ) Multiplier (
        .in1(input_1),
        .in2(input_2),
        .out(out_mul_wire)
    );

    function real to_real(input [FIXED_BITS-1:0] value);
        begin
            to_real = $itor($signed(value)) / (1.0 * (1 << FRACTION_BITS));
        end
    endfunction

    function real to_real_mul(input [2*FIXED_BITS-1:0] value);
        real scale_factor;
        begin
            scale_factor = (1.0 * (1 << FRACTION_BITS));
            to_real_mul = $itor($signed(value[FRACTION_BITS +: FIXED_BITS])) / (2.0 ** FRACTION_BITS);
        end
    endfunction

    initial begin
        carryInReg = 0;
        
        fd1 = $fopen("data_Q2_14.csv", "r");
        fd2 = $fopen("data_Q4_12.csv", "r");
        fd3 = $fopen("result.csv", "w");
     
        $fwrite(fd3, "Input1_Real,Input2_Real,Sum_Real,Sub_Real,Mul_Real\n");
        
        void'($fgets(line_buffer, fd1)); 
        void'($fgets(line_buffer, fd2)); 

        for(int i = 0; i < NUM_SAMPLES; i++) begin
            void'($fgets(line_buffer, fd1));
            scan_count = $sscanf(line_buffer, "%f,%f,%f,%f", t1, o1, q1, e1);

            void'($fgets(line_buffer, fd2));
            scan_count = $sscanf(line_buffer, "%f,%f,%f,%f", t2, o2, q2, e2);

            value_1 = $realtobits(q1);
            value_2 = $realtobits(q2);

            #1;

            real_sum = to_real(out_add_wire);
            real_sub = to_real(out_sub_wire);
            
            real_mul = to_real_mul(out_mul_wire);
            
            $fwrite(fd3, "%f,%f,%f,%f,%f\n", q1, q2, real_sum, real_sub, real_mul);
        end

        $fclose(fd1);
        $fclose(fd2);
        $fclose(fd3);
        $display("Processing Complete. Results written to result.csv");
        $finish;
    end

endmodule