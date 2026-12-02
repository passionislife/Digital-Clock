module clock_top (
    input  clk, rst,
    input  set_mode, set_minutes, set_hours,
    output [6:0] seg,        // 7 segment lines
    output reg [3:0] an,     // which of the 4 digits is ON (0 = on)
    output dp,
    output led               // seconds blink
);

    // ---------- 1. Clock ----------
    wire [31:0] seconds, minutes, hours;

    digital_clock02 clock_inst (
        .clk(clk), .rst(rst),
        .set_mode(set_mode),
        .set_minutes(set_minutes),
        .set_hours(set_hours),
        .seconds(seconds),
        .minutes(minutes),
        .hours(hours)
    );

    // ---------- 2. Split numbers into digits ----------
    // Example: hours = 12  ->  hours_tens = 1, hours_ones = 2
    wire [3:0] hours_tens   = hours   / 10;
    wire [3:0] hours_ones   = hours   % 10;
    wire [3:0] minutes_tens = minutes / 10;
    wire [3:0] minutes_ones = minutes % 10;

    // ---------- 3. Fast counter to switch between digits ----------
    reg [19:0] refresh;
    always @(posedge clk)
        refresh <= refresh + 1;

    // The top 2 bits change slowly enough (~1 ms per digit)
    // that your eyes see all 4 digits lit at once.
    reg [3:0] digit;   // the digit currently shown

    always @(*) begin
        case (refresh[19:18])
            2'b00: begin an = 4'b1110; digit = minutes_ones; end  // right-most
            2'b01: begin an = 4'b1101; digit = minutes_tens; end
            2'b10: begin an = 4'b1011; digit = hours_ones;   end
            2'b11: begin an = 4'b0111; digit = hours_tens;   end  // left-most
        endcase
    end

    // ---------- 4. Decoder, dot and LED ----------
    seven_segment_decoder dec (.digit(digit), .seg(seg));

    assign dp  = 1'b1;         // decimal point off
    assign led = seconds[0];   // changes every second -> blinks
endmodule