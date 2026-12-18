`timescale 1ns / 1ps

module sensor_filter #(
    parameter FILTER_CYCLES = 100000
)(
    input wire clk,
    input wire reset,

    input wire sensor_a_sync,   // Synchronized sensor A input
    input wire sensor_b_sync,   // Synchronized sensor B input

    output reg sensor_a_filtered,  // Cleaned sensor A output
    output reg sensor_b_filtered   // Cleaned sensor B output
);

    // Counters for both sensors
    integer count_a;
    integer count_b;

    always @(posedge clk) begin

        if (reset) begin

            sensor_a_filtered <= 1'b0;
            sensor_b_filtered <= 1'b0;

            count_a <= 0;
            count_b <= 0;

        end

        else begin

            // Filter for sensor A
            if (sensor_a_sync == sensor_a_filtered) begin

                count_a <= 0;

            end

            else if (count_a >= FILTER_CYCLES - 1) begin

                sensor_a_filtered <= sensor_a_sync;
                count_a <= 0;

            end

            else begin

                count_a <= count_a + 1;

            end


            // Filter for sensor B
            if (sensor_b_sync == sensor_b_filtered) begin

                count_b <= 0;

            end

            else if (count_b >= FILTER_CYCLES - 1) begin

                sensor_b_filtered <= sensor_b_sync;
                count_b <= 0;

            end

            else begin

                count_b <= count_b + 1;

            end

        end

    end

endmodule

