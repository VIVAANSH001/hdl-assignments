// Testbench for Hardware Reaction Timer
// 6 tests covering normal rounds, best time tracking, false start, timeout, reset

module tb;
    reg  clk, rst, stimulus, response;
    wire [15:0] reaction, best_time;
    wire timeout, false_start, active;

    // connect the DUT
    reaction_timer dut (
        .clk         (clk),
        .rst         (rst),
        .stimulus    (stimulus),
        .response    (response),
        .reaction    (reaction),
        .best_time   (best_time),
        .timeout     (timeout),
        .false_start (false_start),
        .active      (active)
    );

    // clock generation
    initial clk = 0;
    always #5 clk = ~clk;

    // fires the stimulus for exactly one cycle
    task fire_stimulus;
        stimulus = 1;
        @(posedge clk);
        stimulus = 0;
    endtask

    // fires the response for exactly one cycle
    task fire_response;
        response = 1;
        @(posedge clk);
        response = 0;
    endtask

    // resets the system for one cycle
    task do_reset;
        rst = 1;
        @(posedge clk);
        rst = 0;
    endtask

    initial begin
        $dumpfile("rt.vcd");
        $dumpvars(0, tb);

        stimulus = 0; response = 0;
        do_reset;

        // test 1 - normal round, respond after 20 cycles
        $display("--- test 1: normal round ---");
        fire_stimulus;
        repeat(20) @(posedge clk);
        fire_response;
        @(posedge clk);
        $display("reaction=%0d best=%0d", reaction, best_time);
        if (reaction == 20 && best_time == 20)
            $display("PASS");
        else
            $display("FAIL got reaction=%0d best=%0d", reaction, best_time);
        do_reset;

        // test 2 - faster round, best_time should update from 20 to 10
        $display("--- test 2: faster round ---");
        fire_stimulus;
        repeat(10) @(posedge clk);
        fire_response;
        @(posedge clk);
        $display("reaction=%0d best=%0d", reaction, best_time);
        if (reaction == 10 && best_time == 10)
            $display("PASS - best updated");
        else
            $display("FAIL");
        do_reset;

        // test 3 - slower round, best_time should stay at 10
        $display("--- test 3: slower round ---");
        fire_stimulus;
        repeat(30) @(posedge clk);
        fire_response;
        @(posedge clk);
        $display("reaction=%0d best=%0d", reaction, best_time);
        if (reaction == 30 && best_time == 10)
            $display("PASS - best held at 10");
        else
            $display("FAIL");
        do_reset;

        // test 4 - press response before stimulus fires
        $display("--- test 4: false start ---");
        fire_response;
        @(posedge clk);
        if (false_start) $display("PASS - false start caught");
        else             $display("FAIL");
        do_reset;

        // test 5 - never respond, should hit timeout after 300 cycles
        $display("--- test 5: timeout ---");
        fire_stimulus;
        repeat(301) @(posedge clk);
        if (timeout) $display("PASS - timeout triggered");
        else         $display("FAIL");
        do_reset;

        // test 6 - best_time should survive rst and hold across rounds
        $display("--- test 6: best persists across rounds ---");
        fire_stimulus;
        repeat(15) @(posedge clk);
        fire_response;
        @(posedge clk);
        $display("round 1 reaction=%0d best=%0d", reaction, best_time);
        do_reset;
        fire_stimulus;
        repeat(25) @(posedge clk);
        fire_response;
        @(posedge clk);
        $display("round 2 reaction=%0d best=%0d", reaction, best_time);
        if (best_time == 10)
            $display("PASS - best still 10 from test 2");
        else
            $display("FAIL");
        do_reset;

        $display("=== done ===");
        $finish;
    end
endmodule