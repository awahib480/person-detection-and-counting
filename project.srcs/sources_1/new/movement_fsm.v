`timescale 1ns / 1ps

module movement_fsm (

    input wire clk,
    input wire reset,

    input wire sensor_a_filtered,
    input wire sensor_b_filtered,

    input wire timeout,

    output reg timer_enable,

    output reg entry_event,
    output reg exit_event

);

    // FSM states
    localparam IDLE        = 4'b0000;
    localparam A_FIRST     = 4'b0001;
    localparam A_BOTH      = 4'b0010;
    localparam A_CLEARED   = 4'b0011;

    localparam B_FIRST     = 4'b0100;
    localparam B_BOTH      = 4'b0101;
    localparam B_CLEARED   = 4'b0110;

    localparam RECOVERY    = 4'b0111;

    reg [3:0] state;
    reg [3:0] next_state;


    // State transition logic
    always @(*) begin

        next_state = state;
        timer_enable = 1'b0;

        // Timeout has priority during an active movement
        if (timeout &&
            (state != IDLE) &&
            (state != RECOVERY)) begin

            next_state = RECOVERY;

        end

        else begin

            case (state)

                // Waiting for a new movement
                IDLE: begin

                    if (sensor_a_filtered && !sensor_b_filtered)
                        next_state = A_FIRST;

                    else if (!sensor_a_filtered && sensor_b_filtered)
                        next_state = B_FIRST;

                    else if (sensor_a_filtered && sensor_b_filtered)
                        next_state = RECOVERY;

                end


                // A activated first
                A_FIRST: begin

                    timer_enable = 1'b1;

                    if (sensor_a_filtered && sensor_b_filtered)
                        next_state = A_BOTH;

                    else if (!sensor_a_filtered && !sensor_b_filtered)
                        next_state = IDLE;

                    else if (!sensor_a_filtered && sensor_b_filtered)
                        next_state = RECOVERY;

                end


                // Both sensors active after A first
                A_BOTH: begin

                    timer_enable = 1'b1;

                    if (!sensor_a_filtered && sensor_b_filtered)
                        next_state = A_CLEARED;

                    else if (!sensor_a_filtered && !sensor_b_filtered)
                        next_state = RECOVERY;

                    else if (sensor_a_filtered && !sensor_b_filtered)
                        next_state = RECOVERY;

                end


                // A cleared first; waiting for B
                A_CLEARED: begin

                    timer_enable = 1'b1;

                    if (!sensor_a_filtered && !sensor_b_filtered)
                        next_state = IDLE;

                    else if (sensor_a_filtered)
                        next_state = RECOVERY;

                end


                // B activated first
                B_FIRST: begin

                    timer_enable = 1'b1;

                    if (sensor_a_filtered && sensor_b_filtered)
                        next_state = B_BOTH;

                    else if (!sensor_a_filtered && !sensor_b_filtered)
                        next_state = IDLE;

                    else if (sensor_a_filtered && !sensor_b_filtered)
                        next_state = RECOVERY;

                end


                // Both sensors active after B first
                B_BOTH: begin

                    timer_enable = 1'b1;

                    if (sensor_a_filtered && !sensor_b_filtered)
                        next_state = B_CLEARED;

                    else if (!sensor_a_filtered && !sensor_b_filtered)
                        next_state = RECOVERY;

                    else if (!sensor_a_filtered && sensor_b_filtered)
                        next_state = RECOVERY;

                end


                // B cleared first; waiting for A
                B_CLEARED: begin

                    timer_enable = 1'b1;

                    if (!sensor_a_filtered && !sensor_b_filtered)
                        next_state = IDLE;

                    else if (sensor_b_filtered)
                        next_state = RECOVERY;

                end


                // Wait until both sensors become inactive
                RECOVERY: begin

                    timer_enable = 1'b0;

                    if (!sensor_a_filtered && !sensor_b_filtered)
                        next_state = IDLE;

                end


                default: begin

                    next_state = RECOVERY;

                end

            endcase

        end

    end


    // State register and event generation
    always @(posedge clk) begin

        if (reset) begin

            state <= IDLE;

            entry_event <= 1'b0;
            exit_event <= 1'b0;

        end

        else begin

            state <= next_state;

            // Events are normally LOW
            entry_event <= 1'b0;
            exit_event <= 1'b0;

            // Confirm completed entry
            if ((state == A_CLEARED) &&
                !sensor_a_filtered &&
                !sensor_b_filtered &&
                !timeout) begin

                entry_event <= 1'b1;

            end

            // Confirm completed exit
            else if ((state == B_CLEARED) &&
                     !sensor_a_filtered &&
                     !sensor_b_filtered &&
                     !timeout) begin

                exit_event <= 1'b1;

            end

        end

    end

endmodule

