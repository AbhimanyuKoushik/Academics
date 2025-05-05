module alarm_handler (
    input clk,

    input [7:0] input_sec,
    input [7:0] input_min,
    input [7:0] input_hour,

    input [7:0] alarm_time_sec,
    input [7:0] alarm_time_min,
    input [7:0] alarm_time_hour,

    output reg alarm_sound
);

  always @(posedge clk) begin
    if (input_sec  == alarm_time_sec &&
        input_min  == alarm_time_min &&
        input_hour == alarm_time_hour)
      alarm_sound <= 1;
    else
      alarm_sound <= 0;
  end
endmodule
