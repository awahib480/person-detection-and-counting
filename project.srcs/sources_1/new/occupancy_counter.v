`timescale 1ns / 1ps

module occupancy_counter (
    input wire clk,
    input wire reset,
    input wire entry_event,
    input wire exit_event,
    output reg [6:0] occupancy
);

    always @(posedge clk) begin

        if (reset) begin
            occupancy <= 0;
        end
        
        // entry event recorded from movement_fsm
        else if (entry_event && !exit_event) begin

            if (occupancy < 99) begin
                occupancy <= occupancy + 1;
            end

        end

        // exit event recorded from movement_fsm
        else if (exit_event && !entry_event) begin

            if (occupancy > 0) begin
                occupancy <= occupancy - 1;
            end

        end

    end

endmodule
