// Testbench for Combination Lock
// Tests correct code, wrong then correct, lockout, locked stays locked, reset

module tb;
    reg clk, rst, enter;
    reg [3:0] digit;
    wire unlocked, locked;

    // connect the DUT
    combo_lock dut (
        .clk      (clk),
        .rst      (rst),
        .digit    (digit),
        .enter    (enter),
        .unlocked (unlocked),
        .locked   (locked)
    );

    // clock generation
    initial clk = 0;
    always #5 clk = ~clk;

    // task to press a single digit
    // sets digit, pulses enter for one cycle, then brings it low
    task press(input [3:0] d);
        digit = d;
        enter = 1;
        @(posedge clk);
        enter = 0;
        @(posedge clk);
    endtask

    initial begin
        $dumpfile("lock.vcd");
        $dumpvars(0, tb);

        rst = 1; enter = 0; digit = 0;
        repeat(2) @(posedge clk);
        rst = 0;

        // test 1 - enter correct code 2-9-8-0-7, should unlock
        $display("--- test 1: correct code ---");
        press(2); press(9); press(8); press(0); press(7);
        @(posedge clk);
        if (unlocked) $display("PASS - opened!");
        else          $display("FAIL");
        rst = 1; @(posedge clk); rst = 0;

        // test 2 - enter one wrong digit then retry with correct code
        // wrong digit resets sequence but doesn't eat all attempts
        $display("--- test 2: wrong then correct ---");
        press(2); press(5); // 5 is wrong for D2, resets to IDLE
        press(2); press(9); press(8); press(0); press(7); // correct retry
        @(posedge clk);
        if (unlocked) $display("PASS - opened after retry!");
        else          $display("FAIL");
        rst = 1; @(posedge clk); rst = 0;

        // test 3 - enter 5 wrong attempts, should trigger lockout
        $display("--- test 3: lockout ---");
        press(1); press(1); press(1); press(1); press(1);
        @(posedge clk);
        if (locked) $display("PASS - locked out!");
        else        $display("FAIL");

        // test 4 - try correct code while locked, should stay locked
        $display("--- test 4: locked stays locked ---");
        press(2); press(9); press(8); press(0); press(7);
        @(posedge clk);
        if (locked && !unlocked) $display("PASS - lockout held");
        else                     $display("FAIL");
        rst = 1; @(posedge clk); rst = 0;

        // test 5 - after reset, correct code should work again
        $display("--- test 5: after reset ---");
        press(2); press(9); press(8); press(0); press(7);
        @(posedge clk);
        if (unlocked) $display("PASS - all good");
        else          $display("FAIL");

        $display("=== done ===");
        $finish;
    end
endmodule