/*
ARGUMENTS:
    clk: 100 MHz system clock
    DATA_From_HX711_unbuff: raw data comming from the HX711 (JA[1]
    PD_SCK (JA[2]) is the clock output that controls data flow
    data_good after succesfully reading data from hx711 set  high
    data_out this is the sampled data from hx711 in signed 2 form
    
    MODULE OVERVIEW:
    Double buffer data line from the hx711 ( reduce chance of meta stability entering system)
    while in IDLE state, wait for the DATA line from thehx711 to go low -> READ.
    READ the 24 bits-> EXTRA
    EXTRA: send an extra clock pulse to set gain to 128 -> LATCH
    LATCH: set the output, data_good -> IDLE    
*/


module Read_HX711(
    input  wire clk,
    input  wire DATA_From_HX711_unbuff,
    output reg  PD_SCK = 0,
    output reg  data_good = 0,
    output reg  signed [23:0] data_out
);

typedef enum {IDLE, READ, EXTRA, LATCH} STATES_E;
STATES_E STATE = IDLE;

reg DATA_sync1 = 1, DATA_sync2 = 1;
reg [7:0] counter = 0;
reg [4:0] bit_count = 0;

parameter CLKS_PER_HALF = 100;  // adjust for timing

reg [23:0] shift_reg;

// Synchronize DATA line 
always @(posedge clk) begin
    DATA_sync1 <= DATA_From_HX711_unbuff;
    DATA_sync2 <= DATA_sync1;
end

// State Machine 
always @(posedge clk) begin
    case (STATE)

        //IDLE 
        IDLE: begin
            data_good <= 0;
            PD_SCK <= 0;

            if (DATA_sync2 == 0) begin  // HX711 data ready
                bit_count <= 0;
                shift_reg <= 0;
                counter <= 0;
                STATE <= READ;
            end
        end

        // READ 24 BITS 
        READ: begin
            if (counter < CLKS_PER_HALF) begin
                counter <= counter + 1;
            end else begin
                counter <= 0;
                PD_SCK <= ~PD_SCK;

                if (PD_SCK == 1) begin   // read on rising edge
                    shift_reg <= {shift_reg[22:0], DATA_sync2};
                    bit_count <= bit_count + 1;

                    if (bit_count == 23) begin
                        bit_count <= 0;
                        STATE <= EXTRA;
                    end
                end
            end
        end

        // SEND EXTRA PULSES (GAIN SET) 
        EXTRA: begin
            if (counter < CLKS_PER_HALF) begin
                counter <= counter + 1;
            end else begin
                counter <= 0;
                PD_SCK <= ~PD_SCK;

                if (PD_SCK == 1) begin
                    bit_count <= bit_count + 1;
                        STATE <= LATCH;
                end
            end
        end

        // Set output,data good and return to idle
        LATCH: begin
            data_out <= shift_reg;   // still in 2's complement
            data_good <= 1;
            STATE <= IDLE;
        end
        default : STATE <=  IDLE; 
    endcase
end

endmodule
