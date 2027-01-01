`timescale 1ns / 1ps

module tb_seatbelt_fsm;

    reg        clk;
    reg        reset;
    reg        ignition;
    reg        belt_fastened;
    reg        vehicle_moving;
    wire       warning_led;
    wire       buzzer;

    // Tracks which test case is active (1 to 4) for easy viewing in GTKWave
    reg [2:0]  test_case;

    // Instantiate the Unit Under Test (UUT)
    seatbelt_fsm #(.TIMEOUT(5)) uut (
        .clk(clk),
        .reset(reset),
        .ignition(ignition),
        .belt_fastened(belt_fastened),
        .vehicle_moving(vehicle_moving),
        .warning_led(warning_led),
        .buzzer(buzzer)
    );

    // 10 ns clock period (100 MHz simulation clock)
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        // Waveform dump for GTKWave
        $dumpfile("seatbelt_wave.vcd");
        $dumpvars(0, tb_seatbelt_fsm);

        // Initial reset
        test_case      = 0;
        reset          = 1;
        ignition       = 0;
        belt_fastened  = 0;
        vehicle_moving = 0;
        repeat (2) @(posedge clk);
        reset = 0;
        @(posedge clk);

        // ---------------------------------------------------------
        // Case 1: Belt fastened BEFORE the timeout (after 2 cycles)
        // ---------------------------------------------------------
        $display("--- Case 1: Belt fastened before timeout ---");
        test_case     = 1;
        ignition      = 1;
        belt_fastened = 0;
        repeat (3) @(posedge clk); // LED turns on, timer counts 0 -> 1
        belt_fastened = 1;         // Fasten before hitting 5 cycles
        repeat (2) @(posedge clk);
        ignition      = 0;
        belt_fastened = 0;
        repeat (2) @(posedge clk);

        // ---------------------------------------------------------
        // Case 2: Belt NEVER fastened (times out -> buzzer turns on)
        // ---------------------------------------------------------
        $display("--- Case 2: Belt never fastened (timeout) ---");
        test_case     = 2;
        ignition      = 1;
        belt_fastened = 0;
        repeat (8) @(posedge clk); // Enough cycles for TIMEOUT=5 + buzzer on
        ignition      = 0;
        repeat (2) @(posedge clk);

        // ---------------------------------------------------------
        // Case 3: Vehicle starts moving with belt unfastened
        // ---------------------------------------------------------
        $display("--- Case 3: Vehicle moves with belt unfastened ---");
        test_case      = 3;
        ignition       = 1;
        belt_fastened  = 0;
        vehicle_moving = 0;
        repeat (2) @(posedge clk); // LED_WARNING active
        vehicle_moving = 1;        // Starts moving -> immediate buzzer
        repeat (3) @(posedge clk);
        belt_fastened  = 1;        // Fasten belt -> both LED & buzzer turn off
        repeat (2) @(posedge clk);
        vehicle_moving = 0;
        ignition       = 0;
        belt_fastened  = 0;
        repeat (2) @(posedge clk);

        // ---------------------------------------------------------
        // Case 4: Ignition turned off midway (during LED_WARNING)
        // ---------------------------------------------------------
        $display("--- Case 4: Ignition turned off midway ---");
        test_case     = 4;
        ignition      = 1;
        belt_fastened = 0;
        repeat (3) @(posedge clk); // LED_WARNING active, timer counting
        ignition      = 0;         // Turn off ignition -> resets to IDLE
        repeat (3) @(posedge clk);

        $display("--- Simulation complete ---");
        $finish;
    end

    // Monitor signal changes in terminal
    initial begin
        $monitor("t=%0t | Case=%0d | ign=%b belt=%b mov=%b | state=%0d timer=%0d | LED=%b Buzzer=%b",
                 $time, test_case, ignition, belt_fastened, vehicle_moving,
                 uut.state, uut.timer, warning_led, buzzer);
    end

endmodule