// Traffic Light Controller
// Controls a 4-way intersection with a pedestrian crossing button
// Uses a Moore FSM with 6 states

module tl_ctrl (
    input wire clk,       // clock signal
    input wire rst,       // reset - snaps everything back to S0
    input wire btn,       // pedestrian crossing button
    output reg [1:0] ns,  // north-south light (00=red, 01=yellow, 10=green)
    output reg [1:0] ew,  // east-west light (same encoding)
    output reg walk       // pedestrian walk signal
);

    // how long each phase lasts (in clock cycles)
    parameter G_TIME = 20;  // green phase
    parameter Y_TIME = 3;   // yellow phase
    parameter P_TIME = 15;  // pedestrian crossing (when button pressed)
    parameter SAF    = 3;   // safety buffer (short all-red gap even without button)

    // light output values
    parameter RED = 2'b00;
    parameter YEL = 2'b01;
    parameter GRN = 2'b10;

    // the 6 FSM states
    parameter S0 = 3'd0; // NS green, EW red
    parameter S1 = 3'd1; // NS yellow, EW red
    parameter S2 = 3'd2; // all red, pedestrian wait (after NS)
    parameter S3 = 3'd3; // EW green, NS red
    parameter S4 = 3'd4; // EW yellow, NS red
    parameter S5 = 3'd5; // all red, pedestrian wait (after EW)

    reg [2:0] curr_s;    // current state
    reg [4:0] cnt;       // timer counter, counts up every cycle
    reg ped_latch;       // remembers if button was pressed (btn only pulses for 1 cycle)

    // sequential block - handles state transitions and timer
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            // reset everything back to start
            curr_s    <= S0;
            cnt       <= 0;
            ped_latch <= 0;
        end else begin
            // latch the button press so we don't miss it
            if (btn)
                ped_latch <= 1;

            cnt <= cnt + 1; // timer counts up every cycle

            case (curr_s)
                // NS green - wait G_TIME cycles then go yellow
                S0: if (cnt == G_TIME - 1) begin
                    curr_s <= S1;
                    cnt    <= 0;
                end

                // NS yellow - wait Y_TIME cycles then go to ped wait
                S1: if (cnt == Y_TIME - 1) begin
                    curr_s <= S2;
                    cnt    <= 0;
                end

                // pedestrian wait after NS - longer if button was pressed
                S2: if (cnt == (ped_latch ? P_TIME : SAF) - 1) begin
                    curr_s    <= S3;
                    cnt       <= 0;
                    ped_latch <= 0; // clear the latch after crossing
                end

                // EW green - same as S0 but for EW direction
                S3: if (cnt == G_TIME - 1) begin
                    curr_s <= S4;
                    cnt    <= 0;
                end

                // EW yellow
                S4: if (cnt == Y_TIME - 1) begin
                    curr_s <= S5;
                    cnt    <= 0;
                end

                // pedestrian wait after EW
                S5: if (cnt == (ped_latch ? P_TIME : SAF) - 1) begin
                    curr_s    <= S0;
                    cnt       <= 0;
                    ped_latch <= 0;
                end

                // safety net - if somehow in unknown state, reset
                default: begin
                    curr_s <= S0;
                    cnt    <= 0;
                end
            endcase
        end
    end

    // combinational block - sets outputs based on current state
    // defaults everything to red/off first so we never get unintended latches
    always @(*) begin
        ns   = RED;
        ew   = RED;
        walk = 0;

        case (curr_s)
            S0: begin ns = GRN; ew = RED;  end
            S1: begin ns = YEL; ew = RED;  end
            S2: begin ns = RED; ew = RED; walk = ped_latch; end // walk only if button pressed
            S3: begin ns = RED; ew = GRN;  end
            S4: begin ns = RED; ew = YEL;  end
            S5: begin ns = RED; ew = RED; walk = ped_latch; end
            default: begin ns = RED; ew = RED; end
        endcase
    end

endmodule