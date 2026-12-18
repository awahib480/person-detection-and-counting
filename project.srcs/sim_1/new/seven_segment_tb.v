
`timescale 1ns / 1ps

module seven_segment_tb;

    reg clk;
    reg reset;
    reg [6:0] occupancy;

    wire [6:0] seg;
    wire [3:0] an;
    wire dp;

    // Instantiate the display module
    seven_segment uut (
        .clk(clk),
        .reset(reset),
        .occupancy(occupancy),
        .seg(seg),
        .an(an),
        .dp(dp)
    );

    // Generate 100 MHz clock
    always #5 clk = ~clk;


    // Convert a decimal digit into seven-segment code
    function [6:0] digit_to_seg;
        input [3:0] digit;

        begin
            case (digit)
                4'd0: digit_to_seg = 7'b0000001;
                4'd1: digit_to_seg = 7'b1001111;
                4'd2: digit_to_seg = 7'b0010010;
                4'd3: digit_to_seg = 7'b0000110;
                4'd4: digit_to_seg = 7'b1001100;
                4'd5: digit_to_seg = 7'b0100100;
                4'd6: digit_to_seg = 7'b0100000;
                4'd7: digit_to_seg = 7'b0001111;
                4'd8: digit_to_seg = 7'b0000000;
                4'd9: digit_to_seg = 7'b0000100;

                default: digit_to_seg = 7'b1111111;
            endcase
        end
    endfunction


    // Automatic output checker
    always @(negedge clk) begin
    
        #1;  // Allow combinational outputs to settle
    
        if (!reset) begin

            // Check ones digit
            if (an == 4'b1110) begin

                if (seg !== digit_to_seg(occupancy % 10)) begin
                    $display("FAIL: Ones digit incorrect!");
                    $display("Occupancy = %d, Seg = %b", occupancy, seg);
                    $stop;
                end

            end

            // Check tens digit
            else if (an == 4'b1101) begin

                if (seg !== digit_to_seg(occupancy / 10)) begin
                    $display("FAIL: Tens digit incorrect!");
                    $display("Occupancy = %d, Seg = %b", occupancy, seg);
                    $stop;
                end

            end

            // Check decimal point
            if (dp !== 1'b1) begin
                $display("FAIL: Decimal point should be OFF!");
                $stop;
            end

        end

    end


    // Main simulation procedure
    initial begin

        clk = 0;
        reset = 1;
        occupancy = 7'd0;

        // Apply reset
        #20;
        reset = 0;

        // Test 00
        $display("Testing occupancy = 00");
        #400000;

        // Test 05
        occupancy = 7'd5;
        $display("Testing occupancy = 05");
        #400000;

        // Test 27
        occupancy = 7'd27;
        $display("Testing occupancy = 27");
        #400000;

        // Test 42
        occupancy = 7'd42;
        $display("Testing occupancy = 42");
        #400000;

        // Test 99
        occupancy = 7'd99;
        $display("Testing occupancy = 99");
        #400000;

        $display("--------------------------------");
        $display("ALL DISPLAY TESTS PASSED!");
        $display("--------------------------------");

        $finish;

    end

endmodule
