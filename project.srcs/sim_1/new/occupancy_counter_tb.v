
`timescale 1ns / 1ps

module occupancy_counter_tb;

    reg clk;
    reg reset;
    reg entry_event;
    reg exit_event;

    wire [6:0] occupancy;

    // Instantiate the occupancy counter
    occupancy_counter uut (
        .clk(clk),
        .reset(reset),
        .entry_event(entry_event),
        .exit_event(exit_event),
        .occupancy(occupancy)
    );

    // Generate 100 MHz clock
    always #5 clk = ~clk;


    // Task to check occupancy
    task check_occupancy;
        input [6:0] expected;
        begin

            if (occupancy !== expected) begin
                $display("FAIL: Expected %d, Got %d",
                         expected, occupancy);
                $stop;
            end

            else begin
                $display("PASS: Occupancy = %d", occupancy);
            end

        end
    endtask


    // Main test procedure
    initial begin

        clk = 0;
        reset = 1;
        entry_event = 0;
        exit_event = 0;

        // Apply reset
        #20;
        reset = 0;

        // Test 1: Initial occupancy
        #10;
        $display("TEST 1: Initial occupancy");
        check_occupancy(7'd0);


        // Test 2: First entry
        @(negedge clk);
        entry_event = 1;
        @(negedge clk);
        entry_event = 0;
        #1;
        $display("TEST 2: First entry");
        check_occupancy(7'd1);


        // Test 3: Multiple entries
        repeat (2) begin
            @(negedge clk);
            entry_event = 1;
            @(negedge clk);
            entry_event = 0;
        end

        #1;
        $display("TEST 3: Multiple entries");
        check_occupancy(7'd3);


        // Test 4: One exit
        @(negedge clk);
        exit_event = 1;
        @(negedge clk);
        exit_event = 0;
        #1;
        $display("TEST 4: One exit");
        check_occupancy(7'd2);


        // Test 5: Underflow protection
        reset = 1;
        @(negedge clk);
        reset = 0;

        @(negedge clk);
        exit_event = 1;
        @(negedge clk);
        exit_event = 0;
        #1;
        $display("TEST 5: Underflow protection");
        check_occupancy(7'd0);


        // Test 6: Overflow protection
        reset = 1;
        @(negedge clk);
        reset = 0;

        // Apply 99 entry events
        repeat (99) begin
            @(negedge clk);
            entry_event = 1;
            @(negedge clk);
            entry_event = 0;
        end

        #1;
        $display("TEST 6: Overflow protection");
        check_occupancy(7'd99);


        // Test 7: Simultaneous events
        @(negedge clk);
        entry_event = 1;
        exit_event = 1;

        @(negedge clk);
        entry_event = 0;
        exit_event = 0;

        #1;
        $display("TEST 7: Simultaneous events");
        check_occupancy(7'd99);


        $display("--------------------------------");
        $display("ALL COUNTER TESTS PASSED!");
        $display("--------------------------------");

        $finish;

    end

endmodule
