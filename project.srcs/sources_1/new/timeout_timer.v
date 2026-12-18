`timescale 1ns / 1ps

module timeout_timer #(
    parameter CLOCK_FREQ_HZ = 100_000_000,
    parameter TIMEOUT_SECONDS = 3
)(
    input wire clk,
    input wire reset,
    input wire enable,
    output reg timeout
);

    // 3 million clock cycles need to be counted
    localparam TIMEOUT_CYCLES =
        CLOCK_FREQ_HZ * TIMEOUT_SECONDS;

    reg [31:0] count;   // 32-bit reg for storing counter

    always @(posedge clk) begin

        if (reset) begin
            count <= 0;
            timeout <= 0;
        end

        // timer not enabled
        else if (!enable) begin
            count <= 0;
            timeout <= 0;
        end

        // timer enabled
        else if (!timeout) begin

            if (count >= TIMEOUT_CYCLES - 1) begin
                timeout <= 1;
            end

            else begin
                count <= count + 1;
            end

        end

    end

endmodule
