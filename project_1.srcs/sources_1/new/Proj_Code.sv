`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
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
DATE Updated: 11/28/2025
Version number: 1.0
Left Off: Currnelty works. need to add UART module and send data to UART. 
debugging why 
*/

module Proj_Code(
input CLK100MHZ,
input DataIn,
input BTNU,
input BTNC,
output PD_SCK,
output reg  [15:0] LED,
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
    //assign weight = 24'b101010101010101010101010;
   
    UART_Driver Uart(.in_CLK(CLK100MHZ), .in_WEIGHT(weight), .in_data_good(data_good), .op_data(Uart_Data_out)); 
    //assign LED = testData[23:8];
endmodule
