`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/25/2025 02:04:07 PM
// Design Name: 
// Module Name: Debounce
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

/*
module Debounce(

    );
endmodule

*/

//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Josh Benner 
// 
// Create Date: 10/23/2025 01:30:21 PM
// Design Name: 
// Module Name: Lab4_code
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

// top  module
/*module top_Module(input CLK100MHZ, input BTNC,output reg LED16_B);
wire out;
debounce db1(.pb_1(BTNC),.clk(CLK100MHZ),.pb_out(out));

// when output changes from high to low toggle led state
always @(posedge out)
LED16_B = ~LED16_B; 

endmodule 
*/

/*
turn the 100 MHz system clock into  400 Hz clk 
(100*10^6)/250000 = 400
with a 50% duty cycle 
*/  
module clock_div(
input clk_100M, 
output reg slow_clk
    );
    reg [26:0] counter =0;
    always @(posedge  clk_100M)
    begin
     counter <= (counter >= 249999)?0:counter+1; 
     slow_clk <= (counter >= 125000)?1'b0:1'b1;
     end
endmodule

// create fip flop whose output is D
module my_dff(input DFF_CLOCK,D, output reg Q);
always @(posedge  DFF_CLOCK)
Q <= D;  
endmodule

//debounce button by using two flip flops, feeding button
// press into first flip flop, and then the output of first
//flip flop into a second flip flop, whose output is the button
// press. We use a slower clk and this process to filter out the
// bouncing from the button press. 
module debounce(input pb_1,clk,output pb_out);
wire slow_clk;
wire Q1,Q2,Q2_bar,Q0;
clock_div U1(clk,slow_clk); 
my_dff d0(slow_clk,pb_1,Q0); //flipflop 1
my_dff d1(slow_clk,Q0,Q1); //flipflop 2 is fed the output from flip flop 1
assign pb_out = ~Q1 & Q0; 
endmodule 