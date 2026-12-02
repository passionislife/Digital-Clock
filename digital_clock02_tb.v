`timescale 1ns/1ps

module digital_clock02_tb;

    // Testbench inputs
    reg clk;
    reg rst;
    reg set_mode;
    reg set_minutes;
    reg set_hours;

    // Testbench outputs
    wire [31:0] seconds;
    wire [31:0] minutes;
    wire [31:0] hours;

    // Instantiate DUT
    digital_clock02 uut (
        .clk(clk),
        .rst(rst),
        .set_mode(set_mode),
        .set_minutes(set_minutes),
        .set_hours(set_hours),
        .seconds(seconds),
        .minutes(minutes),
        .hours(hours)
    );

    // Clock generation: 10 ns period
    always #5 clk = ~clk;

    initial begin

        // Initialize inputs
        clk = 0;
        rst = 1;
        set_mode = 0;
        set_minutes = 0;
        set_hours = 0;

        // Generate waveform file
        $dumpfile("digital_clock02_tb.vcd");
        $dumpvars(0, digital_clock02_tb);
        // Display values
        $monitor("Time=%0t ns | Hours=%0d | Minutes=%0d | Seconds=%0d | SetMode=%b | SetMinutes=%b | SetHours=%b",
         $time, hours, minutes, seconds, set_mode, set_minutes, set_hours);
        // Apply reset
        #20;
        rst = 0;



        // Test normal clock operation
        #10;

        // Enter time-setting mode
        set_mode = 1;

        // Increment minutes
        set_minutes = 1;
        #20;
        set_minutes = 0;
        #20;

        // Increment hours
        set_hours = 1;
        #20;
        set_hours = 0;
        #20;

        // Exit time-setting mode
        set_mode = 0;

        // Test normal clock operation again
        #50;

        // Test reset
        rst = 1;
        #20;
        rst = 0;

        #50;

        $display("Simulation completed.");
        $finish;

    end

endmodule