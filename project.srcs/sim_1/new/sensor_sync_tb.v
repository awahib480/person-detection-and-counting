
`timescale 1ns / 1ps

module sensor_sync_tb;

    reg clk;
    reg reset;
    reg sensor_a_raw;
    reg sensor_b_raw;

    wire sensor_a_sync;
    wire sensor_b_sync;

    // Instantiate the sensor synchronizer
    sensor_sync uut (
        .clk(clk),
        .reset(reset),
        .sensor_a_raw(sensor_a_raw),
        .sensor_b_raw(sensor_b_raw),
        .sensor_a_sync(sensor_a_sync),
        .sensor_b_sync(sensor_b_sync)
    );

    // Generate 100 MHz clock (10 ns period)
    always #5 clk = ~clk;

    initial begin

        // Initial conditions
        clk = 0;
        reset = 1;
        sensor_a_raw = 0;
        sensor_b_raw = 0;

        // Apply reset
        #20;
        @(negedge clk);
        reset = 0;

        // TEST 1: Both sensors initially inactive
        #10;
        if (sensor_a_sync == 0 && sensor_b_sync == 0)
            $display("PASS: Initial sensor outputs are LOW");
        else begin
            $display("FAIL: Initial sensor outputs incorrect");
            $stop;
        end

        // TEST 2: Activate sensor A
        @(negedge clk);
        sensor_a_raw = 1;

        @(posedge clk);
        #1;
        if (sensor_a_sync == 0)
            $display("PASS: Sensor A not synchronized too early");
        else begin
            $display("FAIL: Sensor A synchronized too early");
            $stop;
        end

        @(posedge clk);
        #1;
        if (sensor_a_sync == 1)
            $display("PASS: Sensor A synchronized after two clock edges");
        else begin
            $display("FAIL: Sensor A synchronization failed");
            $stop;
        end

        // TEST 3: Activate sensor B independently
        @(negedge clk);
        sensor_b_raw = 1;

        @(posedge clk);
        #1;
        if (sensor_b_sync == 0)
            $display("PASS: Sensor B not synchronized too early");
        else begin
            $display("FAIL: Sensor B synchronized too early");
            $stop;
        end

        @(posedge clk);
        #1;
        if (sensor_b_sync == 1)
            $display("PASS: Sensor B synchronized after two clock edges");
        else begin
            $display("FAIL: Sensor B synchronization failed");
            $stop;
        end

        // TEST 4: Reset both sensors
        @(negedge clk);
        reset = 1;

        @(posedge clk);
        #1;

        if (sensor_a_sync == 0 && sensor_b_sync == 0)
            $display("PASS: Reset clears both synchronized outputs");
        else begin
            $display("FAIL: Reset did not clear outputs");
            $stop;
        end

        // End simulation
        $display("--------------------------------");
        $display("ALL SENSOR SYNC TESTS PASSED!");
        $display("--------------------------------");

        $finish;

    end

endmodule
