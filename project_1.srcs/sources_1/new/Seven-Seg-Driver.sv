`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/20/2025 04:02:55 PM
// Design Name: 
// Module Name: Seven-Seg-Driver
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/04/2024 05:28:10 PM
// Design Name: 
// Module Name: Lab5
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
// We need 24 bits to hold 9999999 because if you take log base 2 of 9999999 it is 23.2534965199
// therefore you need 24 bits to hold 9999999 and the 25th bit to dispaly the negative sign.
// Thus the range is -9999999 to 9999999. 
//////////////////////////////////////////////////////////////////////////////////
/*module top_module(input clk_100MHz,
                  input [15:0]SW,
                  output  [7:0]SEG,
                  output  [7:0]AN
    );

    signed_bcd_driver myBCDriver(clk_100MHz, {SW[15], 9'b000000000, SW[14:0]}, SEG, AN,SW[2:0]);
endmodule
*/
module Seven_Seg_Driver(input CLK,
                        input [24:0] SIGNED_INT_DISPLAY,
                        output reg [6:0]segment,
                        output reg [7:0]anode,
                        reg [2:0] in 

    );
    parameter TICKS_PER_DIGIT = 100000;
    reg [16:0] TICK_COUNT = 0;
    reg NEGATIVE = 0;
    reg [2:0] selected_digit = 0;
    reg [3:0] active_segment = 0;
    reg [27:0]bcd;
    reg flag; 
    integer i;
    

    always @(posedge CLK) begin
        if(TICK_COUNT < TICKS_PER_DIGIT) begin
            TICK_COUNT = TICK_COUNT+1;
        end
        else begin
            TICK_COUNT = 0;
            selected_digit = (selected_digit>7)?0:selected_digit+1;
            if((in == (selected_digit+1)) && (in !=0))
            flag =0;
            else
            flag=1; 
            case(selected_digit)
                3'b000: begin
                    active_segment = bcd[3:0];
                    anode = 8'b11111110;
                    
                end
                3'b001: begin
                    active_segment = bcd[7:4];
                    anode = 8'b11111101;
                end
                3'b010: begin
                    active_segment = bcd[11:8];
                    anode = 8'b11111011;
                end
                3'b011: begin
                    active_segment = bcd[15:12];
                    anode = 8'b11110111;
                end
                3'b100: begin
                    active_segment = bcd[19:16];
                    anode = 8'b11101111;
                end
                3'b101: begin
                    active_segment = bcd[23:20];
                    anode = 8'b11011111;
                end
                3'b110: begin
                    active_segment = bcd[27:24];
                    anode = 8'b10111111;
                end
                3'b111: begin
                    active_segment = NEGATIVE?4'b1010:4'b1011;
                    anode = 8'b01111111;
                end
            endcase
        end
    end
    
    always @(posedge CLK) begin
        case(active_segment)
            4'b0000: segment = {(7'b0000001),flag};
            4'b0001: segment = {(7'b1001111),flag};
            4'b0010: segment = {(7'b0010010),flag};
            4'b0011: segment = {(7'b0000110),flag};
            4'b0100: segment = {(7'b1001100),flag};
            4'b0101: segment = {(7'b0100100),flag};
            4'b0110: segment = {(7'b0100000),flag};
            4'b0111: segment = {(7'b0001111),flag};
            4'b1000: segment = {(7'b0000000),flag};
            4'b1001: segment = {(7'b0000100),flag};
            4'b1010: segment = {(7'b1111110),flag}; //negative dash
            default: segment = 8'b11111111; //blank
       endcase 
    end
    
        
    always @(SIGNED_INT_DISPLAY) begin
        NEGATIVE <= SIGNED_INT_DISPLAY[24];
        bcd=0;		 	
        for (i=0;i<24;i=i+1) begin					              //Iterate once for each bit in input number
           if (bcd[3:0] >= 5) bcd[3:0] = bcd[3:0] + 3;		        //If any BCD digit is >= 5, add three
           if (bcd[7:4] >= 5) bcd[7:4] = bcd[7:4] + 3;
           if (bcd[11:8] >= 5) bcd[11:8] = bcd[11:8] + 3;
           if (bcd[15:12] >= 5) bcd[15:12] = bcd[15:12] + 3;
           if (bcd[19:16] >= 5) bcd[19:16] = bcd[19:16] + 3;
           if (bcd[23:20] >= 5) bcd[23:20] = bcd[23:20] + 3;
           if (bcd[27:24] >= 5) bcd[27:24] = bcd[27:24] + 3;
           bcd = {bcd[26:0],SIGNED_INT_DISPLAY[23-i]};				//Shift one bit, and shift in proper bit from input 
        end
    end
    
    
endmodule
