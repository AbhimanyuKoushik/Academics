`timescale 1s/1ms
module digital_clock_tb;
    // Clock and resets
    reg clk = 0;
    reg reset;

    // Time control
    reg set_time;
    reg [7:0] input_sec, input_min, input_hour;
    reg AM_PM;

    // Date control
    reg set_date;
    reg [7:0] input_day, input_month;
    reg [15:0] input_year;

    // Timer control
    reg set_timer, start_timer, stop_timer;
    reg [7:0] timer_input_min, timer_input_sec;

    // Alarm control
    reg [7:0] alarm_time_sec, alarm_time_min, alarm_time_hour;

    // Outputs
    wire [7:0] current_24_sec, current_24_min, current_24_hour;
    wire [7:0] display_sec, display_min, display_hour;
    wire [7:0] current_day, current_month;
    wire [15:0] current_year;
    wire [7:0] timer_min, timer_sec;
    wire timer_running, timer_done;
    wire alarm_sound;

    // Instantiate modules
    clock_time_handle clk_mod (
      .clk(clk), .AM_PM(AM_PM), .set_time(set_time),
      .input_sec(input_sec), .input_min(input_min), .input_hour(input_hour),
      .current_24_sec(current_24_sec),
      .current_24_min(current_24_min),
      .current_24_hour(current_24_hour),
      .display_sec(display_sec),
      .display_min(display_min),
      .display_hour(display_hour)
    );

    date_handler date_mod (
      .clk(clk), .reset(reset), .set_date(set_date),
      .input_day(input_day),
      .input_month(input_month),
      .input_year(input_year),
      .current_24_hour(current_24_hour),
      .current_24_min(current_24_min),
      .current_24_sec(current_24_sec),
      .current_day(current_day),
      .current_month(current_month),
      .current_year(current_year)
    );

    timer_handler timer_mod (
      .clk(clk), .reset(reset),
      .start_timer(start_timer),
      .stop_timer(stop_timer),
      .set_timer(set_timer),
      .input_min(timer_input_min),
      .input_sec(timer_input_sec),
      .timer_min(timer_min),
      .timer_sec(timer_sec),
      .timer_running(timer_running),
      .timer_done(timer_done)
    );

    alarm_handler alarm_mod (
      .clk(clk),
      .input_sec(current_24_sec),
      .input_min(current_24_min),
      .input_hour(current_24_hour),
      .alarm_time_sec(alarm_time_sec),
      .alarm_time_min(alarm_time_min),
      .alarm_time_hour(alarm_time_hour),
      .alarm_sound(alarm_sound)
    );

    // Generate clock
    always #0.5 clk = ~clk;

    // Generate VCD dump
    initial begin
      $dumpfile("simulation.vcd");
      $dumpvars(0, digital_clock_tb);
    end

    // Test sequence
    initial begin
      reset        = 1;
      set_time     = 0; input_sec = 0; input_min = 0; input_hour = 0; AM_PM = 0;
      set_date     = 0; input_day = 1; input_month = 1; input_year = 2025;
      set_timer    = 0; start_timer = 0; stop_timer = 0; timer_input_min = 0; timer_input_sec = 0;
      alarm_time_sec = 0; alarm_time_min = 0; alarm_time_hour = 0;

      #20 reset = 0;
      // ... (your test vectors as before) ...
      #100 $finish;
    end

    // Monitor
    initial begin
      $monitor("Time %0t | Clock %0d:%0d:%0d | Date %0d/%0d/%0d | Timer %0d:%0d (run=%b done=%b) | Alarm=%b",
               $time,
               current_24_hour, current_24_min, current_24_sec,
               current_day, current_month, current_year,
               timer_min, timer_sec, timer_running, timer_done,
               alarm_sound);
    end
endmodule
