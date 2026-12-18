
`timescale 1ns / 1ps

module movement_fsm_tb;

    reg clk;
    reg reset;

    reg sensor_a_filtered;
    reg sensor_b_filtered;
    reg timeout;

    wire timer_enable;
    wire entry_event;
    wire exit_event;

    // Instantiate movement FSM
    movement_fsm uut (
        .clk(clk),
        .reset(reset),
        .sensor_a_filtered(sensor_a_filtered),
        .sensor_b_filtered(sensor_b_filtered),
        .timeout(timeout),
        .timer_enable(timer_enable),
        .entry_event(entry_event),
        .exit_event(exit_event)
    );

    // Generate 100 MHz clock
    always #5 clk = ~clk;


    // Task to apply sensor inputs
    task apply_sensors;
        input a;
        input b;

        begin
            @(negedge clk);
            sensor_a_filtered = a;
            sensor_b_filtered = b;

            @(posedge clk);
            #1;
        end
    endtask


    // Task to check that no event is generated
    task check_no_event;
        begin
            if (entry_event == 0 && exit_event == 0)
                $display("PASS: No occupancy event generated");
            else begin
                $display("FAIL: Unexpected occupancy event");
                $stop;
            end
        end
    endtask


    initial begin

        clk = 0;
        reset = 1;

        sensor_a_filtered = 0;
        sensor_b_filtered = 0;
        timeout = 0;


        // Apply reset
        repeat (2) @(negedge clk);
        reset = 0;


        // TEST 1: Initial IDLE condition
        @(posedge clk);
        #1;

        check_no_event();
        $display("TEST 1 PASSED: Initial IDLE");


        // TEST 2: Valid ENTRY
        // Sequence: 00 -> 10 -> 11 -> 01 -> 00

        apply_sensors(1, 0);
        apply_sensors(1, 1);
        apply_sensors(0, 1);
        apply_sensors(0, 0);

        if (entry_event == 1 && exit_event == 0)
            $display("TEST 2 PASSED: Valid ENTRY detected");
        else begin
            $display("FAIL: Valid ENTRY not detected");
            $stop;
        end

        @(posedge clk);
        #1;
        check_no_event();


        // TEST 3: Valid EXIT
        // Sequence: 00 -> 01 -> 11 -> 10 -> 00

        apply_sensors(0, 1);
        apply_sensors(1, 1);
        apply_sensors(1, 0);
        apply_sensors(0, 0);

        if (exit_event == 1 && entry_event == 0)
            $display("TEST 3 PASSED: Valid EXIT detected");
        else begin
            $display("FAIL: Valid EXIT not detected");
            $stop;
        end

        @(posedge clk);
        #1;
        check_no_event();


        // TEST 4: Incomplete ENTRY
        // Sequence: 00 -> 10 -> 00

        apply_sensors(1, 0);
        apply_sensors(0, 0);

        check_no_event();
        $display("TEST 4 PASSED: Incomplete ENTRY rejected");


        // TEST 5: Incomplete EXIT
        // Sequence: 00 -> 01 -> 00

        apply_sensors(0, 1);
        apply_sensors(0, 0);

        check_no_event();
        $display("TEST 5 PASSED: Incomplete EXIT rejected");


        // TEST 6: Reverse movement after A first
        // Sequence: 00 -> 10 -> 11 -> 10 -> 00

        apply_sensors(1, 0);
        apply_sensors(1, 1);
        apply_sensors(1, 0);

        check_no_event();

        apply_sensors(0, 0);

        check_no_event();
        $display("TEST 6 PASSED: Reverse movement rejected");


        // TEST 7: Simultaneous sensor activation
        // Sequence: 00 -> 11 -> 00

        apply_sensors(1, 1);

        check_no_event();

        apply_sensors(0, 0);

        check_no_event();
        $display("TEST 7 PASSED: Simultaneous activation rejected");


        // TEST 8: Timeout handling

        apply_sensors(1, 0);

        @(negedge clk);
        timeout = 1;

        @(posedge clk);
        #1;

        check_no_event();

        if (timer_enable == 0)
            $display("PASS: Timer disabled during recovery");
        else begin
            $display("FAIL: Timer still enabled during recovery");
            $stop;
        end

        @(negedge clk);
        timeout = 0;

        // Sensors remain active: FSM must stay in recovery
        @(posedge clk);
        #1;

        if (uut.state == 4'b0111)
            $display("PASS: FSM remains in RECOVERY");
        else begin
            $display("FAIL: FSM left RECOVERY too early");
            $stop;
        end

        // Both sensors become inactive
        apply_sensors(0, 0);

        if (uut.state == 4'b0000)
            $display("TEST 8 PASSED: Timeout recovery completed");
        else begin
            $display("FAIL: FSM did not return to IDLE");
            $stop;
        end


        // Final result
        $display("--------------------------------");
        $display("ALL MOVEMENT FSM TESTS PASSED!");
        $display("--------------------------------");

        $finish;

    end

endmodule
