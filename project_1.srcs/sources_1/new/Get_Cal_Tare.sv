`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/24/2025 01:43:03 PM
// Design Name: 
// Module Name: Get_Cal_Tare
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
ARGUMENTS:
CLK: 100 MHz system clock
RAWSTRAIN: 2's complement data from the HX711
data_good: pulse from when the data has be succesfully read
TARE_BUTTON: BTNU On the FPGA, sets the tare value
CAL_BUTTON: BTNC on the FPGA, Set the calibrated value 
CALIBRATE_VAL: ouput for the measured calibrated value (signed 2's comp)
TARE_VAL: ouput for the measured tare value (signed 2's comp)

MODULE OVERVIEW:
Debounce both buttons. 
If a button is pressed capture the measured value and assign it to its 
corresponding variable. 
*/

module Get_Cal_Tare(input CLK, 
input signed [23:0] RAWSTRAIN,
input data_good,
input wire TARE_BUTTON,                     //button  for TARE
input wire CAL_BUTTON,                      // button for calibrate
output reg signed [23:0] CALIBRATE_VAL,
output reg signed [23:0] TARE_VAL
    );
    logic Tare_Flag;    // Button pressed for TARE
    logic Cal_Flag;     // Button pressed for Calibrate  
       
   debounce db1(.pb_1(TARE_BUTTON),.clk(CLK),.pb_out(Tare_Flag));
   debounce db2(.pb_1(CAL_BUTTON),.clk(CLK),.pb_out(Cal_Flag));

    
  always @(posedge Tare_Flag)begin
        TARE_VAL <= RAWSTRAIN;      
    end
    
    always @(posedge Cal_Flag)begin
        CALIBRATE_VAL <= RAWSTRAIN-TARE_VAL;  
    end 
endmodule
