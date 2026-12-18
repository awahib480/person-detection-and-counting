`timescale 1ns / 1ps

module seven_segment (
    input wire clk,
    input wire reset,
    input wire [6:0] occupancy,
    output reg [6:0] seg,
    output reg [7:0] an,
    output reg dp
);

    reg [15:0] refresh_count;
    reg [3:0] digit;

    wire [3:0] tens;
    wire [3:0] ones;

    assign tens = occupancy / 10;
    assign ones = occupancy % 10;

    // Refresh counter
    always @(posedge clk) begin
        if (reset)
            refresh_count <= 0;
        else
            refresh_count <= refresh_count + 1;
    end

    // Select which digit to display
    always @(*) begin
    
        dp = 1'b1;
        digit = 4'd0;
    
        if (refresh_count[15] == 1'b0) begin
            digit = ones;
            an[7:0] = 8'b11111110;
        end
        else begin
            digit = tens;
            an[7:0] = 8'b11111101;
        end
    
        case (digit)
            4'd0: seg = 7'b0000001;
            4'd1: seg = 7'b1001111;
            4'd2: seg = 7'b0010010;
            4'd3: seg = 7'b0000110;
            4'd4: seg = 7'b1001100;
            4'd5: seg = 7'b0100100;
            4'd6: seg = 7'b0100000;
            4'd7: seg = 7'b0001111;
            4'd8: seg = 7'b0000000;
            4'd9: seg = 7'b0000100;
            default: seg = 7'b1111111;
        endcase
    
    end
    
 endmodule