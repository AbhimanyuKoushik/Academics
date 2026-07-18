module testbench;
    
    reg clk;
    reg rst;

    reg [7:0] data_in;
    reg valid;

    wire tx_out;
    wire busy;

    always #5 clk = ~clk;

    serializer inst(
        .clk(clk),
        .rst(rst),
        .data_in(data_in),
        .valid(valid),

        .tx_out(tx_out),
        .busy(busy)
    )

    task send_test_data(input [7:0] input_data, input validilty);
        data_in = input_data
        valid = validilty;

        reg [9:0] out_data;
        integer i;
        for(i = 0; i < 8; i=i+1) begin
            out_data <= {out_data[8:0], tx_out}
        end

        if(out_data != {{1'b0}, {data_in}, {1'b1}}) $display("wrong output\n");
    endtask

    initial begin
        rst = 1'b1;
        #5 rst = 1'b0;

        send_test_data(8'b10011011, 1'b0);
endmodule
