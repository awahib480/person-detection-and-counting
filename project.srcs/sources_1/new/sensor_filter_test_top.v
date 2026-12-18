
`timescale 1ns / 1ps

module sensor_filter_test_top (
    input wire clk,
    input wire reset,
    input wire sensor_a_raw,
    input wire sensor_b_raw,
    output wire [1:0] led
);

    // Step 1: Normalize active-LOW sensor outputs
    wire sensor_a_active;
    wire sensor_b_active;

    assign sensor_a_active = ~sensor_a_raw;
    assign sensor_b_active = ~sensor_b_raw;

    // Step 2: Synchronized signals
    wire sensor_a_sync;
    wire sensor_b_sync;

    sensor_sync sync_unit (
        .clk(clk),
        .reset(reset),
        .sensor_a_raw(sensor_a_active),
        .sensor_b_raw(sensor_b_active),
        .sensor_a_sync(sensor_a_sync),
        .sensor_b_sync(sensor_b_sync)
    );

    // Step 3: Filtered signals
    wire sensor_a_filtered;
    wire sensor_b_filtered;

    sensor_filter filter_unit (
        .clk(clk),
        .reset(reset),
        .sensor_a_sync(sensor_a_sync),
        .sensor_b_sync(sensor_b_sync),
        .sensor_a_filtered(sensor_a_filtered),
        .sensor_b_filtered(sensor_b_filtered)
    );

    // Step 4: Display filtered detection on LEDs
    assign led[0] = sensor_a_filtered;
    assign led[1] = sensor_b_filtered;

endmodule
