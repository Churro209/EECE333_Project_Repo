`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/25/2025 02:18:06 PM
// Design Name: 
// Module Name: Generate_Cal_Val
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments: Need to play around with DP_LOC works best at 3, gives .5 kg
// work on signed portion, doesnt appear to work. 
// 
//////////////////////////////////////////////////////////////////////////////////

/*
ARGUMENTS:
clk: 100 MHz system clock
TARE: measured tare value set in Get_Cal_Tare module
CALIBRATE_VAL: measured Calibrated value set in Get_Cal_Tare module
RAW_VAL: Read value from the HX711
CALIBRATED_OUTPUT: signed calibrated magnitude ouput 
DP_LOC: set the DP location on the seven segment display

MODULE OVERVIEW:
Set the signed magnitude output from tare value, raw value and calibrated value. 
based on the module in 2024 Project tips.pptx file
*/
module Generate_Cal_Val(input clk,
input signed [23:0] TARE,
input signed [23:0] CALIBRATE_VAL,
input signed [23:0] RAW_VAL,
output [24:0] CALIBRATED_OUTPUT,
output [2:0] DP_LOC
    );
    reg signed [38:0] big_calibrated_output, big_tare,big_calibrate,big_raw=0; 
    parameter signed [38:0] calibration_mass =5;
    always@(posedge clk)begin
        big_tare <= TARE;
        big_calibrate <= (CALIBRATE_VAL == 0)? 1:CALIBRATE_VAL;
        big_raw <= RAW_VAL;
        big_calibrated_output <= ((big_raw-big_tare)*(calibration_mass*10000)/(big_calibrate)); 
    end
    assign CALIBRATED_OUTPUT = big_calibrated_output[24]?{1'b1,(~big_calibrated_output[23:0])}:big_calibrated_output[24:0]; 
    assign DP_LOC =3;
endmodule


