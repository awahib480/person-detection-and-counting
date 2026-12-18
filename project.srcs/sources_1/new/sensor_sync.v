`timescale 1ns / 1ps

module sensor_sync (

    input wire clk,     // FPGA clock input
    input wire reset,   // Resets the synchronizer

    input wire sensor_a_raw,  // Raw signal from sensor A
    input wire sensor_b_raw,  // Raw signal from sensor B

    output reg sensor_a_sync,  // Synchronized output for sensor A
    output reg sensor_b_sync   // Synchronized output for sensor B

);

    // First flip-flop stage
    reg sensor_a_meta;   // First flip-flop for sensor A
    reg sensor_b_meta;   // First flip-flop for sensor B

    always @(posedge clk) begin

        if (reset) begin

            sensor_a_meta <= 1'b0;
            sensor_b_meta <= 1'b0;

            sensor_a_sync <= 1'b0;
            sensor_b_sync <= 1'b0;

        end

        else begin

            // First stage: sample raw sensor signals
            sensor_a_meta <= sensor_a_raw;
            sensor_b_meta <= sensor_b_raw;

            // Second stage: synchronize the signals
            sensor_a_sync <= sensor_a_meta;
            sensor_b_sync <= sensor_b_meta;

        end

    end

endmodule
