`timescale 1ns/1ps

module tb_rca_8bit;
    reg  [7:0] a;
    reg  [7:0] b;
    reg        cin;
    wire [7:0] sum;
    wire       cout;

    integer i;
    reg [8:0] expected;

    rca_8bit dut (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    initial begin
        $timeformat(-9, 2, " ns", 9);
        $dumpfile("wave.vcd");
        $dumpvars(0, tb_rca_8bit);

        $display("     Time |   a |   b | cin | cout | sum | Status");
        $display("----------+-----+-----+-----+------+-----+----------------------");

        // Directed edge cases
        a = 8'd0;   b = 8'd0;   cin = 1'b0; #10; check_result("0+0");
        a = 8'd255; b = 8'd1;   cin = 1'b0; #10; check_result("255+1");
        a = 8'hFF;  b = 8'h00;  cin = 1'b1; #10; check_result("Full carry prop");
        a = 8'd255; b = 8'd255; cin = 1'b1; #10; check_result("Max 255+255+1");

        // Random test vectors
        for (i = 0; i < 10; i = i + 1) begin
            a   = $random;
            b   = $random;
            cin = $random;
            #10;
            check_result("Random");
        end

        $finish;
    end

    task check_result(input [127:0] label);
        begin
            expected = a + b + cin;
            if ({cout, sum} === expected)
                $display("%9t | %3d | %3d |  %b  |   %b  | %3d | PASS (%0s)", $time, a, b, cin, cout, sum, label);
            else
                $display("%9t | %3d | %3d |  %b  |   %b  | %3d | FAIL (%0s, exp=%3d)", $time, a, b, cin, cout, sum, label, expected);
        end
    endtask
endmodule