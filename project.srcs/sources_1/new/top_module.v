
`timescale 1ns / 1ps

module top_module (
    input wire clk,
    input wire reset,

    // Active-LOW IR sensor inputs
    input wire sensor_a_raw,
    input wire sensor_b_raw,

    // Seven-segment display
    output wire [6:0] seg,
    output wire [7:0] an,
    output wire dp,

    // Sensor status LEDs
    output wire [1:0] led
);

    // =====================================================
    // 1. SENSOR POLARITY NORMALIZATION
    // Raw sensor: 0 = detected, 1 = inactive
    // Internal logic: 1 = detected, 0 = inactive
    // =====================================================

    wire sensor_a_active;
    wire sensor_b_active;

    assign sensor_a_active = ~sensor_a_raw;
    assign sensor_b_active = ~sensor_b_raw;


    // =====================================================
    // 2. INTERNAL SIGNALS
    // =====================================================

    wire sensor_a_sync;
    wire sensor_b_sync;

    wire sensor_a_filtered;
    wire sensor_b_filtered;

    wire timer_enable;
    wire entry_event;
    wire exit_event;
    wire timeout;

    wire [6:0] occupancy;


    // =====================================================
    // 3. SENSOR SYNCHRONIZER
    // =====================================================

    sensor_sync sync_unit (
        .clk(clk),
        .reset(reset),
        .sensor_a_raw(sensor_a_active),
        .sensor_b_raw(sensor_b_active),
        .sensor_a_sync(sensor_a_sync),
        .sensor_b_sync(sensor_b_sync)
    );


    // =====================================================
    // 4. SENSOR FILTER
    // =====================================================

    sensor_filter filter_unit (
        .clk(clk),
        .reset(reset),
        .sensor_a_sync(sensor_a_sync),
        .sensor_b_sync(sensor_b_sync),
        .sensor_a_filtered(sensor_a_filtered),
        .sensor_b_filtered(sensor_b_filtered)
    );


    // =====================================================
    // 5. MOVEMENT FSM
    // =====================================================

    movement_fsm fsm_unit (
        .clk(clk),
        .reset(reset),
        .sensor_a_filtered(sensor_a_filtered),
        .sensor_b_filtered(sensor_b_filtered),
        .timeout(timeout),
        .timer_enable(timer_enable),
        .entry_event(entry_event),
        .exit_event(exit_event)
    );


    // =====================================================
    // 6. TIMEOUT TIMER
    // =====================================================

    timeout_timer timer_unit (
        .clk(clk),
        .reset(reset),
        .enable(timer_enable),
        .timeout(timeout)
    );


    // =====================================================
    // 7. OCCUPANCY COUNTER
    // =====================================================

    occupancy_counter counter_unit (
        .clk(clk),
        .reset(reset),
        .entry_event(entry_event),
        .exit_event(exit_event),
        .occupancy(occupancy)
    );


    // =====================================================
    // 8. SEVEN-SEGMENT DISPLAY
    // =====================================================

    seven_segment display_unit (
        .clk(clk),
        .reset(reset),
        .occupancy(occupancy),
        .seg(seg),
        .an(an),
        .dp(dp)
    );


    // =====================================================
    // 9. STATUS LEDS
    // =====================================================

    assign led[0] = sensor_a_filtered;
    assign led[1] = sensor_b_filtered;

endmodule
