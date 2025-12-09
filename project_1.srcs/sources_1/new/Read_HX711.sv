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

// -------- Synchronize DATA line --------
always @(posedge clk) begin
    DATA_sync1 <= DATA_From_HX711_unbuff;
    DATA_sync2 <= DATA_sync1;
end

// -------- State Machine --------
always @(posedge clk) begin
    case (STATE)

        // ---------------- IDLE ----------------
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

        // ---------------- READ 24 BITS ----------------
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

        // ----------- SEND EXTRA PULSES (GAIN SET) -----------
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

        // ---------------- OUTPUT CLEAN ----------------
        LATCH: begin
            data_out <= shift_reg;   // still in 2's complement
            data_good <= 1;
            STATE <= IDLE;
        end

    endcase
end

endmodule
