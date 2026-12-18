
`timescale 1ns / 1ps

module sensor_filter_tb;

    reg clk;
    reg reset;
    reg sensor_a_sync;
    reg sensor_b_sync;

    wire sensor_a_filtered;
    wire sensor_b_filtered;

    // Instantiate sensor filter with a small test value
    sensor_filter #(
        .FILTER_CYCLES(5)
    ) uut (
        .clk(clk),
        .reset(reset),
        .sensor_a_sync(sensor_a_sync),
        .sensor_b_sync(sensor_b_sync),
        .sensor_a_filtered(sensor_a_filtered),
        .sensor_b_filtered(sensor_b_filtered)
    );

    // Generate clock: 10 ns period
    always #5 clk = ~clk;

    initial begin

        clk = 0;
        reset = 1;
        sensor_a_sync = 0;
        sensor_b_sync = 0;

        // Apply reset
        repeat (2) @(negedge clk);
        reset = 0;

        // TEST 1: Initial outputs
        @(posedge clk);
        #1;

        if (sensor_a_filtered == 0 &&
            sensor_b_filtered == 0)
            $display("PASS: Initial outputs are LOW");
        else begin
            $display("FAIL: Initial outputs incorrect");
            $stop;
        end

        // TEST 2: Short HIGH pulse on sensor A
        @(negedge clk);
        sensor_a_sync = 1;

        repeat (3) @(negedge clk);
        sensor_a_sync = 0;

        repeat (2) @(negedge clk);
        #1;

        if (sensor_a_filtered == 0)
            $display("PASS: Short pulse rejected");
        else begin
            $display("FAIL: Short pulse accepted");
            $stop;
        end

        // TEST 3: Stable HIGH on sensor A
        @(negedge clk);
        sensor_a_sync = 1;

        repeat (6) @(negedge clk);
        #1;

        if (sensor_a_filtered == 1)
            $display("PASS: Stable HIGH accepted");
        else begin
            $display("FAIL: Stable HIGH not accepted");
            $stop;
        end

        // TEST 4: Stable LOW on sensor A
        @(negedge clk);
        sensor_a_sync = 0;

        repeat (6) @(negedge clk);
        #1;

        if (sensor_a_filtered == 0)
            $display("PASS: Stable LOW accepted");
        else begin
            $display("FAIL: Stable LOW not accepted");
            $stop;
        end

        // TEST 5: Sensor B operates independently
        @(negedge clk);
        sensor_b_sync = 1;

        repeat (6) @(negedge clk);
        #1;

        if (sensor_b_filtered == 1 &&
            sensor_a_filtered == 0)
            $display("PASS: Sensors filtered independently");
        else begin
            $display("FAIL: Independent filtering failed");
            $stop;
        end

        // Finish simulation
        $display("--------------------------------");
        $display("ALL SENSOR FILTER TESTS PASSED!");
        $display("--------------------------------");

        $finish;

    end

endmodule
