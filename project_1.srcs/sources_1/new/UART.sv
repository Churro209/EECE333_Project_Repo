`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/01/2025 12:34:04 PM
// Design Name: 
// Module Name: UART_Driver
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
// Left Off:  trying to output 25 bits of data
//////////////////////////////////////////////////////////////////////////////////

/*//////////////////////////////////////////////////////////////////////////////////
Arguments:
in_clk is the 100 MHz system clock
in_WEIGHT is measured weight value in signed magnitude
in_data_good is a pulse sent from Read_HX711 module after correclty reading data 
from HX7111
op_data is JA[3] of the FPGA that transmist the UART data out

module Overview:
When data is corectly read from the HX711, move frolm IDLE state to SEND_DATA state.
Transmists bits at a 9600 Baud rate. Once all bits are set move back to IDLE state.
//////////////////////////////////////////////////////////////////////////////////*/

module UART_Driver(
input in_CLK,
input [24:0] in_WEIGHT,
input in_data_good, 
output reg op_data 
    );
    
    typedef enum{IDLE, SEND_DATA} UART_STATES_E;
    UART_STATES_E state = IDLE;
    parameter ticks_per_bit = 10417;                                            // 100e^6/BAUD_RATE 
    reg [14:0] counter;                                                         // keep track of clock ticks         
    reg UART_BUSY=0;                                                                                                                                                                                            
    reg [15:0] bit_count;                                                       // keep track of how many bits transmitted
    reg [39:0] data_tx;                                                         // data to transmitte 
     
    always @(posedge  in_CLK)
    begin
            case(state)
                IDLE    :   begin
                                counter <= 0; 
                                bit_count <= 0;   
                                op_data <= 1;                                   //IDLE high 
                                if((in_data_good == 1) && (UART_BUSY == 0))
                                begin
                                    state <= SEND_DATA;
                                    UART_BUSY <= 1; 
                                    data_tx <= {                                // concatenate start/stop bits with data to transmitte
                                        1'b1,7'b0,in_WEIGHT[24],1'b0,
                                        1'b1,in_WEIGHT[23:16],1'b0,
                                        1'b1,in_WEIGHT[15:8],1'b0,
                                        1'b1,in_WEIGHT[7:0],1'b0
                                    };  
                                end
                                else begin
                                    state <= IDLE; 
                                end
                      
                            end
                       
                SEND_DATA : begin
                                // Check clock ticks 
                                if (counter < ticks_per_bit-1)
                                    counter <= counter + 1;
                                else 
                                    begin  
                                        counter <=0;
                                        op_data <= data_tx[bit_count];  // send data LSB first 
                                        if(bit_count == 39)begin
                                            state <= IDLE;
                                            UART_BUSY <=0;
                                             bit_count <=0; 
                                       end else
                                        bit_count <= bit_count+1;  
                                    end
                            end
            default : state <= IDLE; 
        endcase
    end
endmodule

