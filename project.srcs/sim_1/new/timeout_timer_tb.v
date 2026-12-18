
`timescale 1ns / 1ps

module timeout_timer_tb;

    reg clk;
    reg reset;
    reg enable;

    wire timeout;

    timeout_timer #(
        .CLOCK_FREQ_HZ(10),
        .TIMEOUT_SECONDS(1)
    ) uut (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .timeout(timeout)
    );

    // 10 ns clock period
    always #5 clk = ~clk;

    initial begin

        clk = 0;
        reset = 1;
        enable = 0;

        // Initial reset
        repeat (2) @(negedge clk);
        reset = 0;

        // TEST 1: Timer disabled
        repeat (5) @(negedge clk);

        if (timeout == 0)
            $display("PASS: Timer remains inactive when disabled");
        else begin
            $display("FAIL: Timer activated while disabled");
            $stop;
        end

        // TEST 2: Enable timer
        @(negedge clk);
        enable = 1;

        // Wait for exactly 10 rising clock edges
        repeat (10) @(posedge clk);
        #1;

        if (timeout == 1)
            $display("PASS: Timeout activated after 10 clock cycles");
        else begin
            $display("FAIL: Timeout did not activate");
            $stop;
        end

        // TEST 3: Timeout remains HIGH
        repeat (3) @(posedge clk);
        #1;

        if (timeout == 1)
            $display("PASS: Timeout remains HIGH while enabled");
        else begin
            $display("FAIL: Timeout did not remain HIGH");
            $stop;
        end

        // TEST 4: Disable timer
        @(negedge clk);
        enable = 0;

        @(posedge clk);
        #1;

        if (timeout == 0)
            $display("PASS: Disabling timer clears timeout");
        else begin
            $display("FAIL: Timeout did not clear");
            $stop;
        end

        // TEST 5: Start a new timing cycle
        @(negedge clk);
        enable = 1;

        repeat (10) @(posedge clk);
        #1;

        if (timeout == 1)
            $display("PASS: Timer starts a new timing cycle");
        else begin
            $display("FAIL: New timing cycle failed");
            $stop;
        end

        $display("--------------------------------");
        $display("ALL TIMEOUT TIMER TESTS PASSED!");
        $display("--------------------------------");

        $finish;

    end

endmodule
