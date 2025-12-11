`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Josh Benner
// 
// Create Date: 11/06/2025 01:38:45 PM
// Design Name: 
// Module Name: Proj_Code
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
// JA[2] = clk FPGA out
// JA[1] = DATA ( input) 
// JA[3] = UART out
//////////////////////////////////////////////////////////////////////////////////

/*
ARGUMENTS: 
CLK100MHZ: 100 MHz SYSTEM CLOCK
DataIn (JA[1]): Data line from the hx711
BTNU: button from FPGA (Used for tare)
BTNC: button from FPGA (Used for calibrate)
PD_SCK JA[2]: Clock output generated in the Read_ HX711 module sent to the hx711 
SEG: seven segment displays on FPGA
AN: anodes on the FPGA for seven segments
Uart_Data_out (JA[3]): Send the signed magnitude out using UART protocol

MODULE OVERVIEW:
top module for the Project.
Read_HX711: manages the communication between the HX711 and the FPGA
Get_Cal_Tare: sets the cal and tare value when button is pressed.
Generate_Cal_Val: computes the signed magnitude weight value measured on the load cell. This value is 
sent to the seven segment and the uart.
Seven_Seg_Driver: manages the data sent out to the seven segment display.
 UART_Driver: Send the signed magnitude value out following the UART protocol. 
*/

module Proj_Code(
input CLK100MHZ,
input DataIn,
input BTNU,
input BTNC,
output PD_SCK,
output  [7:0]SEG,
output  [7:0]AN,
output Uart_Data_out // UART data out
    );
    wire data_good; 
    wire signed [23:0] testData;
    wire [24:0] weight; 
    wire [2:0] DP; 
    wire signed [23:0] calibrate_val;
    wire signed [23:0] tare_val;
    
    Read_HX711 D1(.clk(CLK100MHZ),.DATA_From_HX711_unbuff(DataIn), .PD_SCK(PD_SCK),.data_good(data_good),.data_out(testData));
    Get_Cal_Tare T1(.CLK(CLK100MHZ),.RAWSTRAIN(testData),.data_good(data_good),.TARE_BUTTON(BTNU),.CAL_BUTTON(BTNC),.CALIBRATE_VAL(calibrate_val),.TARE_VAL(tare_val));
    Generate_Cal_Val G1(.clk(CLK100MHZ),.TARE(tare_val),.CALIBRATE_VAL(calibrate_val),.RAW_VAL(testData),.CALIBRATED_OUTPUT(weight),.DP_LOC(DP));   
    Seven_Seg_Driver S1(.CLK(CLK100MHZ),.SIGNED_INT_DISPLAY(weight),.segment(SEG),.anode(AN),.in(DP));   
    UART_Driver Uart(.in_CLK(CLK100MHZ), .in_WEIGHT(weight), .in_data_good(data_good), .op_data(Uart_Data_out));
endmodule
