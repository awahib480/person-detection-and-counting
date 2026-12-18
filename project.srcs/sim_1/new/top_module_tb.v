
`timescale 1ns / 1ps

module top_module_tb;

    reg clk;
    reg reset;

    reg sensor_a_raw;
    reg sensor_b_raw;

    wire [6:0] seg;
    wire [3:0] an;
    wire dp;
    wire [1:0] led;

    // Instantiate complete system
    top_module uut (
        .clk(clk),
        .reset(reset),
        .sensor_a_raw(sensor_a_raw),
        .sensor_b_raw(sensor_b_raw),
        .seg(seg),
        .an(an),
        .dp(dp),
        .led(led)
    );

    // 100 MHz clock
    always #5 clk = ~clk;


    // Apply raw sensor inputs and wait
    // until the filtered outputs reach the requested values.
    task apply_sensors;
        input a;
        input b;
    
        begin
            @(negedge clk);
    
            sensor_a_raw = ~a;
            sensor_b_raw = ~b;
    
            wait (
                uut.sensor_a_filtered == a &&
                uut.sensor_b_filtered == b
            );
    
            repeat (3) @(posedge clk);
            #1;
        end
    endtask


    initial begin

        clk = 0;
        reset = 1;

        sensor_a_raw = 1;
        sensor_b_raw = 1;


        // TEST 1: Reset
        repeat (3) @(negedge clk);
        reset = 0;

        repeat (3) @(posedge clk);
        #1;

        if (uut.occupancy == 0)
            $display("PASS: Initial occupancy is zero");
        else begin
            $display("FAIL: Initial occupancy incorrect");
            $stop;
        end


        // TEST 2: Valid ENTRY
        // 00 -> 10 -> 11 -> 01 -> 00

        apply_sensors(1, 0);
        apply_sensors(1, 1);
        apply_sensors(0, 1);
        apply_sensors(0, 0);

        if (uut.occupancy == 1)
            $display("PASS: Valid entry increased occupancy to 1");
        else begin
            $display("FAIL: Valid entry not counted");
            $stop;
        end


        // TEST 3: Valid EXIT
        // 00 -> 01 -> 11 -> 10 -> 00

        apply_sensors(0, 1);
        apply_sensors(1, 1);
        apply_sensors(1, 0);
        apply_sensors(0, 0);

        if (uut.occupancy == 0)
            $display("PASS: Valid exit decreased occupancy to 0");
        else begin
            $display("FAIL: Valid exit not counted");
            $stop;
        end


        // TEST 4: Incomplete ENTRY
        // 00 -> 10 -> 00

        apply_sensors(1, 0);
        apply_sensors(0, 0);

        if (uut.occupancy == 0)
            $display("PASS: Incomplete entry rejected");
        else begin
            $display("FAIL: Incomplete entry counted");
            $stop;
        end


        // TEST 5: Incomplete EXIT
        // 00 -> 01 -> 00

        apply_sensors(0, 1);
        apply_sensors(0, 0);

        if (uut.occupancy == 0)
            $display("PASS: Incomplete exit rejected");
        else begin
            $display("FAIL: Incomplete exit counted");
            $stop;
        end


        // Final result
        $display("--------------------------------");
        $display("ALL TOP MODULE TESTS PASSED!");
        $display("--------------------------------");

        $finish;

    end

endmodule
