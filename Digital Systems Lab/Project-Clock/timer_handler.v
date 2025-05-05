module timer_handler (
    input clk,
    input reset,
    input start_timer,
    input stop_timer,
    input set_timer,
    input [7:0] input_min,
    input [7:0] input_sec,

    output reg [7:0] timer_min,
    output reg [7:0] timer_sec,
    output reg       timer_running,
    output reg       timer_done
);

  reg [7:0] max_min = 8'd10;

  always @(posedge clk or posedge reset) begin
    if (reset) begin
      timer_min     <= 8'd0;
      timer_sec     <= 8'd0;
      timer_running <= 1'b0;
      timer_done    <= 1'b0;
    end else if (set_timer) begin
      // limit to max_min
      timer_min     <= (input_min > max_min ? max_min : input_min);
      timer_sec     <= input_sec;
      timer_running <= 1'b0;
      timer_done    <= 1'b0;
    end else if (start_timer) begin
      timer_running <= 1'b1;
      timer_done    <= 1'b0;
    end else if (stop_timer) begin
      timer_running <= 1'b0;
    end else if (timer_running) begin
      if (timer_sec == 8'd0) begin
        if (timer_min == 8'd0) begin
          timer_running <= 1'b0;
          timer_done    <= 1'b1;
        end else begin
          timer_min <= timer_min - 1;
          timer_sec <= 8'd59;
        end
      end else begin
        timer_sec <= timer_sec - 1;
      end
    end
  end
endmodule
