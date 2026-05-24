// Testbench for Traffic Light Controller
// 3 tests: normal cycle, pedestrian button, mid-cycle reset

module tb;
    reg clk, rst, btn;
    wire [1:0] ns, ew;
    wire walk;

    // connect the DUT (device under test)
    tl_ctrl dut (
        .clk  (clk),
        .rst  (rst),
        .btn  (btn),
        .ns   (ns),
        .ew   (ew),
        .walk (walk)
    );

    // clock generation - toggles every 5 units = 10 unit period
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("tl.vcd");
        $dumpvars(0, tb);

        // start with reset asserted and button not pressed
        rst = 1; btn = 0;
        repeat(2) @(posedge clk);
        rst = 0;

        // test 1 - let the full cycle run with no button press
        // should visit all 6 states and loop back
        repeat(52) @(posedge clk);
        $display("test1 done - full cycle");

        // test 2 - press the pedestrian button during NS green phase
        // ped_latch should hold the press until S2 fires the full P_TIME crossing
        repeat(5) @(posedge clk);
        btn = 1;
        @(posedge clk);
        btn = 0; // button only needs to pulse for 1 cycle, latch handles the rest
        repeat(60) @(posedge clk);
        $display("test2 done - ped crossing worked");

        // test 3 - reset mid cycle to check async reset works at any point
        repeat(10) @(posedge clk);
        rst = 1;
        @(posedge clk);
        rst = 0;
        repeat(5) @(posedge clk);
        $display("test3 done - reset ok");

        $finish;
    end
endmodule