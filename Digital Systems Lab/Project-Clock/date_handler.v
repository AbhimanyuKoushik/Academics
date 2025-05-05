module date_handler (
    input clk,
    input reset,
    input set_date,
    input [7:0] input_day,
    input [7:0] input_month,
    input [15:0] input_year,

    // Clock time inputs to detect day changes
    input [7:0] current_24_hour,
    input [7:0] current_24_min,
    input [7:0] current_24_sec,

    // Date outputs
    output reg [7:0] current_day,
    output reg [7:0] current_month,
    output reg [15:0] current_year
);

  reg [7:0] days_in_current_month;

  always @(posedge clk or posedge reset) begin
    if (reset) begin
      current_day   <= 8'd1;
      current_month <= 8'd1;
      current_year  <= 16'd2025;
    end else if (set_date) begin
      current_day   <= input_day;
      current_month <= input_month;
      current_year  <= input_year;
    end else if (current_24_hour == 8'd23 &&
                 current_24_min  == 8'd59 &&
                 current_24_sec  == 8'd59) begin

      // determine days in month
      case (current_month)
        8'd1,3,5,7,8,10,12: days_in_current_month = 8'd31;
        8'd4,6,9,11:        days_in_current_month = 8'd30;
        8'd2: begin
          if (((current_year % 4  == 0) &&
               (current_year % 100 != 0)) ||
               (current_year % 400 == 0))
            days_in_current_month = 8'd29;
          else
            days_in_current_month = 8'd28;
        end
        default: days_in_current_month = 8'd30;
      endcase

      // increment date
      if (current_day == days_in_current_month) begin
        current_day <= 8'd1;
        if (current_month == 8'd12) begin
          current_month <= 8'd1;
          current_year  <= current_year + 1;
        end else begin
          current_month <= current_month + 1;
        end
      end else begin
        current_day <= current_day + 1;
      end
    end
  end
endmodule
