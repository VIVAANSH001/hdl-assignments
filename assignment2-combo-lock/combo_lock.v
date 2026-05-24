// Combination Lock
// 5 digit lock with code 2-9-8-0-7
// 5 wrong attempts triggers a full lockout until reset

module combo_lock (
    input wire clk,
    input wire rst,
    input wire [3:0] digit, // the digit being entered (0-9)
    input wire enter,       // confirm button, press to submit current digit
    output reg unlocked,    // goes high when correct code is entered
    output reg locked       // goes high after 5 failed attempts
);

    // the secret code digits
    parameter D1 = 4'd2;
    parameter D2 = 4'd9;
    parameter D3 = 4'd8;
    parameter D4 = 4'd0;
    parameter D5 = 4'd7;

    parameter MAX_TRIES = 3'd5; // lockout after this many wrong attempts

    // FSM states - one per digit position plus open and locked
    parameter IDLE   = 3'd0; // waiting for first digit
    parameter S1     = 3'd1; // got digit 1 correct, waiting for digit 2
    parameter S2     = 3'd2; // got digits 1-2 correct
    parameter S3     = 3'd3; // got digits 1-3 correct
    parameter S4     = 3'd4; // got digits 1-4 correct, one more to go
    parameter S_OPEN = 3'd5; // all 5 correct - unlocked!
    parameter S_LOCK = 3'd6; // too many wrong attempts - locked out

    reg [2:0] curr_s; // current FSM state
    reg [2:0] tries;  // counts total wrong attempts across all sequence attempts

    // sequential block - handles state transitions and attempt counting
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            curr_s <= IDLE;
            tries  <= 0; // reset attempt counter on rst
        end else begin
            case (curr_s)
                // waiting for first digit of the code
                IDLE: begin
                    if (enter) begin
                        if (digit == D1) curr_s <= S1; // correct, move forward
                        else begin
                            tries  <= tries + 1;
                            // if this wrong attempt hits the limit, lock out
                            curr_s <= (tries + 1 == MAX_TRIES) ? S_LOCK : IDLE;
                        end
                    end
                end

                // got digit 1, waiting for digit 2
                S1: begin
                    if (enter) begin
                        if (digit == D2) curr_s <= S2;
                        else begin
                            tries  <= tries + 1;
                            curr_s <= (tries + 1 == MAX_TRIES) ? S_LOCK : IDLE;
                        end
                    end
                end

                // got digits 1-2, waiting for digit 3
                S2: begin
                    if (enter) begin
                        if (digit == D3) curr_s <= S3;
                        else begin
                            tries  <= tries + 1;
                            curr_s <= (tries + 1 == MAX_TRIES) ? S_LOCK : IDLE;
                        end
                    end
                end

                // got digits 1-3, waiting for digit 4
                S3: begin
                    if (enter) begin
                        if (digit == D4) curr_s <= S4;
                        else begin
                            tries  <= tries + 1;
                            curr_s <= (tries + 1 == MAX_TRIES) ? S_LOCK : IDLE;
                        end
                    end
                end

                // got digits 1-4, waiting for final digit
                S4: begin
                    if (enter) begin
                        if (digit == D5) curr_s <= S_OPEN;
                        else begin
                            tries  <= tries + 1;
                            curr_s <= (tries + 1 == MAX_TRIES) ? S_LOCK : IDLE;
                        end
                    end
                end

                // unlocked - sit here until rst
                S_OPEN: ;

                // locked out - ignore all input until rst
                S_LOCK: ;

                default: curr_s <= IDLE;
            endcase
        end
    end

    // combinational block - drives outputs based on current state
    // both default to 0 so only the active terminal state goes high
    always @(*) begin
        unlocked = 0;
        locked   = 0;
        case (curr_s)
            S_OPEN: unlocked = 1;
            S_LOCK: locked   = 1;
        endcase
    end

endmodule