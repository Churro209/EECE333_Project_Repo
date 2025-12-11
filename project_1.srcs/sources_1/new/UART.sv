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


module UART_Driver(
input in_CLK,
input [24:0] in_WEIGHT,
input in_data_good, 
output reg op_data 
    );
    
    typedef enum{IDLE, SEND_DATA} UART_STATES_E;
    UART_STATES_E state = IDLE;
    //parameter BaudRate = 9600; 
    parameter ticks_per_bit = 10417; // (system clock /(9.6 KHz*2) )/2 half cycle 
    reg [14:0] counter;  
    reg slow_clk;         
    reg UART_BUSY=0; 
    reg [9:0]shift_reg;                                                                                                                                                                        
    reg [15:0] bit_count; 
    reg [39:0] data_tx;
     
    always @(posedge  in_CLK)
    begin
            case(state)
                IDLE    :   begin
                                counter <= 0; 
                                bit_count <= 0; 
                                slow_clk<=0;  
                                op_data <= 1; //IDLE high 
                                if((in_data_good == 1) && (UART_BUSY == 0))
                                begin
                                    state <= SEND_DATA;
                                    UART_BUSY <= 1; 
                                    data_tx <= {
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
                                if (counter < ticks_per_bit-1)
                                    counter <= counter + 1;
                                //send a bit at 9600 Hz
                                else 
                                    begin
                                        counter <=0;
                                        op_data <= data_tx[39-bit_count];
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

