`timescale 1ns / 1ps

module seatbelt_fsm #(
    parameter TIMEOUT = 5  // Number of clock cycles before buzzer turns on
)(
    input  wire       clk,
    input  wire       reset,          // Active-high synchronous reset
    input  wire       ignition,       // 1 = ignition ON, 0 = OFF
    input  wire       belt_fastened,  // 1 = fastened, 0 = unfastened
    input  wire       vehicle_moving, // 1 = moving, 0 = stationary
    output reg        warning_led,
    output reg        buzzer
);

    // State encoding
    localparam [1:0] IDLE           = 2'b00;
    localparam [1:0] LED_WARNING    = 2'b01;
    localparam [1:0] LED_AND_BUZZER = 2'b10;

    reg [1:0] state, next_state;
    reg [2:0] timer; // 3-bit counter (holds values 0 to 7, enough for TIMEOUT = 5)

    // 1. State register and timeout counter (sequential logic)
    always @(posedge clk) begin
        if (reset || !ignition) begin
            state <= IDLE;
            timer <= 3'd0;
        end else begin
            state <= next_state;

            // Count clock cycles only while in LED_WARNING with belt unfastened
            if (state == LED_WARNING && !belt_fastened && !vehicle_moving) begin
                if (timer < TIMEOUT - 1)
                    timer <= timer + 3'd1;
                else
                    timer <= 3'd0;
            end else begin
                timer <= 3'd0;
            end
        end
    end

    // 2. Next-state logic (combinational logic)
    always @(*) begin
        next_state = state;

        if (!ignition) begin
            next_state = IDLE;
        end else begin
            case (state)
                IDLE: begin
                    if (!belt_fastened) begin
                        if (vehicle_moving)
                            next_state = LED_AND_BUZZER;
                        else
                            next_state = LED_WARNING;
                    end
                end

                LED_WARNING: begin
                    if (belt_fastened)
                        next_state = IDLE;
                    else if (vehicle_moving || (timer == TIMEOUT - 1))
                        next_state = LED_AND_BUZZER;
                end

                LED_AND_BUZZER: begin
                    if (belt_fastened)
                        next_state = IDLE;
                end

                default: next_state = IDLE;
            endcase
        end
    end

    // 3. Moore output logic (depends only on current state)
    always @(*) begin
        warning_led = 1'b0;
        buzzer      = 1'b0;

        case (state)
            IDLE: begin
                warning_led = 1'b0;
                buzzer      = 1'b0;
            end
            LED_WARNING: begin
                warning_led = 1'b1;
                buzzer      = 1'b0;
            end
            LED_AND_BUZZER: begin
                warning_led = 1'b1;
                buzzer      = 1'b1;
            end
            default: begin
                warning_led = 1'b0;
                buzzer      = 1'b0;
            end
        endcase
    end

endmodule