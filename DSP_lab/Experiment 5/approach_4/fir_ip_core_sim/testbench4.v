`timescale 1 ns / 1 ps

module testbench4;

    reg clk;
    reg reset_n;

    reg signed [16:0] ast_sink_data;
    reg               ast_sink_valid;
    reg  [1:0]        ast_sink_error;

    wire signed [23:0] ast_source_data;
    wire               ast_source_valid;
    wire  [1:0]        ast_source_error;

    fir_ip_core uut (
        .clk              (clk),
        .reset_n          (reset_n),
        .ast_sink_data    (ast_sink_data),
        .ast_sink_valid   (ast_sink_valid),
        .ast_sink_error   (ast_sink_error),
        .ast_source_data  (ast_source_data),
        .ast_source_valid (ast_source_valid),
        .ast_source_error (ast_source_error)
    );

    initial clk = 0;
    always #5 clk = ~clk; 

    reg signed [16:0] signal_mem [0:999];
    integer out_fd;

    task run_freq_test(input string in_fname, input string out_fname);
        integer fd, i, sample_int, scan_ret;
        begin
            $display("INFO: Starting test for %s", in_fname);
            
            fd = $fopen(in_fname, "r");
            out_fd = $fopen(out_fname, "w");
            
            if (fd == 0 || out_fd == 0) begin
                $display("FATAL: Could not open files for %s", in_fname);
                $finish;
            end

            for (i = 0; i < 1000; i = i + 1) begin
                scan_ret = $fscanf(fd, "%d\n", sample_int);
                signal_mem[i] = sample_int[16:0];
            end
            $fclose(fd);

            reset_n = 0;
            ast_sink_data = 17'sd0;
            ast_sink_valid = 1'b0;
            repeat(20) @(posedge clk);
            reset_n = 1;
            repeat(10) @(posedge clk);

            ast_sink_valid = 1'b1;
            for (i = 0; i < 1000; i = i + 1) begin
                ast_sink_data <= signal_mem[i];
                @(posedge clk);
            end
            
            ast_sink_data <= 17'sd0;
            repeat(99) @(posedge clk);

            ast_sink_valid = 1'b0;

            repeat(150) @(posedge clk);
            
            $fclose(out_fd);
            out_fd = 0; 
            $display("INFO: Completed %s.", in_fname);
        end
    endtask

    initial begin
        run_freq_test("signal_950.txt",  "fir_output_950.txt");
        run_freq_test("signal_1100.txt", "fir_output_1100.txt");
        run_freq_test("signal_2000.txt", "fir_output_2000.txt");
        
        $display("INFO: All frequency simulations complete.");
        $stop;
    end

    always @(posedge clk) begin
        if (ast_source_valid && out_fd != 0) begin
            $fwrite(out_fd, "%0d\n", $signed(ast_source_data));
        end
    end

endmodule
