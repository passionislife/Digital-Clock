`timescale 1ns/1ps

module digital_clock02 (
    input clk, rst,
    input set_mode, set_minutes, set_hours,
    output integer seconds, minutes, hours
);

reg [26:0] count;

parameter divideBy = 1;

// Clock divider
always @(posedge clk) begin
    if (rst) begin
        count <= 0;
    end
    else if (!rst) begin
        if (count == divideBy)
            count <= 0;
        else
            count <= count + 1;
    end
end

// Seconds
always @(posedge clk) begin
    if (rst) begin
        seconds <= 0;
    end
    else if (!rst) begin
        if (count == divideBy && seconds != 59)
            seconds <= seconds + 1;
        else if (count == divideBy && seconds == 59)
            seconds <= 0;
    end
end

// Minutes
always @(posedge clk) begin
    if (rst)
        minutes <= 0;

    // Setting minutes in clock
    else if (set_mode) begin
        if (count == divideBy && set_minutes) begin
            if (minutes == 59)
                minutes <= 0;
            else
                minutes <= minutes + 1;
        end
    end

    // Normal clock incrementing minutes
    else begin
        if (count == divideBy && seconds == 59) begin
            if (minutes == 59)
                minutes <= 0;
            else
                minutes <= minutes + 1;
        end
    end
end

// Hours
always @(posedge clk) begin
    if (rst)
        hours <= 12;

    // Setting hours in clock
    else if (set_mode) begin
        if (count == divideBy && set_hours) begin
            if (hours == 12)
                hours <= 1;
            else
                hours <= hours + 1;
        end
    end

    // Normal clock incrementing hours
    else begin
        if (count == divideBy && seconds == 59 && minutes == 59) begin
            if (hours == 12)
                hours <= 1;
            else
                hours <= hours + 1;
        end
    end
end

endmodule