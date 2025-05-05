module clock_time_handle (
    input clk,
    input AM_PM,
    input set_time,
    input [7:0] input_sec,
    input [7:0] input_min,
    input [7:0] input_hour,
    output reg [7:0] current_24_sec,
    output reg [7:0] current_24_min,
    output reg [7:0] current_24_hour,
    output reg [7:0] display_sec,
    output reg [7:0] display_min,
    output reg [7:0] display_hour
);

  // synchronous time set
  always @(posedge clk) begin
    if (set_time) begin
      current_24_sec  <= input_sec;
      current_24_min  <= input_min;
      current_24_hour <= input_hour;
    end else begin
      // increment seconds/minutes/hours
      if (current_24_sec == 8'd59) begin
        current_24_sec <= 8'd0;
        if (current_24_min == 8'd59) begin
          current_24_min <= 8'd0;
          if (current_24_hour == 8'd23) begin
            current_24_hour <= 8'd0;
          end else begin
            current_24_hour <= current_24_hour + 1;
          end
        end else begin
          current_24_min <= current_24_min + 1;
        end
      end else begin
        current_24_sec <= current_24_sec + 1;
      end
    end
  end

  // Display time in 12-hour or 24-hour format
  always @(*) begin
    display_sec <= current_24_sec;
    display_min <= current_24_min;

    if (AM_PM) begin  // 12-hour format
      if (current_24_hour == 8'd0 || current_24_hour == 8'd12)
        display_hour <= 8'd12;
      else if (current_24_hour > 12)
        display_hour <= current_24_hour - 12;
      else
        display_hour <= current_24_hour;
    end else begin
      display_hour <= current_24_hour;
    end
  end
endmodule
