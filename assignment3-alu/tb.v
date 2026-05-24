// Testbench for 8-bit ALU
// Uses a task to keep tests clean and readable
// 15 tests covering all 8 operations including edge cases

module tb;
    reg [7:0]  a, b;
    reg [3:0]  opcode;
    wire [7:0] result;
    wire       zero, carry;

    // connect the DUT
    alu dut (
        .a      (a),
        .b      (b),
        .opcode (opcode),
        .result (result),
        .zero   (zero),
        .carry  (carry)
    );

    // task to check a single test case
    // waits 10 units for signals to settle then compares actual vs expected
    task check(
        input [7:0] exp_res, // expected result
        input       exp_z,   // expected zero flag
        input       exp_c,   // expected carry flag
        input [7:0] op       // opcode for display
    );
        #10;
        if (result == exp_res && zero == exp_z && carry == exp_c)
            $display("PASS op=%b a=%0d b=%0d result=%0d", op, a, b, result);
        else
            $display("FAIL op=%b a=%0d b=%0d got=%0d expected=%0d", op, a, b, result, exp_res);
    endtask

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, tb);

        // ADD tests
        a = 8'd10;  b = 8'd20;  opcode = 4'b0000; check(8'd30,  0, 0, opcode); // normal add
        a = 8'd200; b = 8'd100; opcode = 4'b0000; check(8'd44,  0, 1, opcode); // overflow, carry should go high
        a = 8'd0;   b = 8'd0;   opcode = 4'b0000; check(8'd0,   1, 0, opcode); // zero flag test

        // SUB tests
        a = 8'd50;  b = 8'd20;  opcode = 4'b0001; check(8'd30,  0, 0, opcode); // normal sub
        a = 8'd10;  b = 8'd10;  opcode = 4'b0001; check(8'd0,   1, 0, opcode); // equal inputs, zero flag

        // AND, OR, XOR - using fixed binary patterns to verify bit behaviour
        a = 8'b11001100; b = 8'b10101010; opcode = 4'b0010; check(8'b10001000, 0, 0, opcode); // AND
        a = 8'b11001100; b = 8'b10101010; opcode = 4'b0011; check(8'b11101110, 0, 0, opcode); // OR
        a = 8'b11001100; b = 8'b10101010; opcode = 4'b0100; check(8'b01100110, 0, 0, opcode); // XOR

        // LEFT SHIFT tests
        a = 8'd3;          b = 8'd0; opcode = 4'b0101; check(8'd6,          0, 0, opcode); // 3 << 1 = 6
        a = 8'b10000001;   b = 8'd0; opcode = 4'b0101; check(8'b00000010,   0, 1, opcode); // top bit shifts out into carry

        // ABS DIFF tests
        a = 8'd100; b = 8'd40;  opcode = 4'b0110; check(8'd60, 0, 0, opcode); // a > b
        a = 8'd40;  b = 8'd100; opcode = 4'b0110; check(8'd60, 0, 0, opcode); // b > a, still positive
        a = 8'd50;  b = 8'd50;  opcode = 4'b0110; check(8'd0,  1, 0, opcode); // equal, zero flag

        // SAT ADD tests
        a = 8'd100; b = 8'd50;  opcode = 4'b0111; check(8'd150, 0, 0, opcode); // normal, no overflow
        a = 8'd200; b = 8'd100; opcode = 4'b0111; check(8'd255, 0, 0, opcode); // would overflow, caps at 255

        $display("=== done ===");
        $finish;
    end
endmodule