// Hardware Reaction Timer
// Measures how many clock cycles between a stimulus signal and the player's response
// Tracks the best (lowest) time across all rounds in a session
// Handles false starts and timeouts

module reaction_timer (
    input wire        clk,       // clock signal
    input wire        rst,       // resets round state but NOT best_time
    input wire        stimulus,  // fires when the round starts (the "go" signal)
    input wire        response,  // player's button press
    output reg [15:0] reaction,  // how many cycles the player took to respond
    output reg [15:0] best_time, // fastest reaction seen this session
    output reg        timeout,   // goes high if player doesn't respond in time
    output reg        false_start, // goes high if player presses before stimulus
    output reg        active     // high while the timer is counting
);

    parameter TIMEOUT_VAL = 16'd300; // max cycles before timeout triggers

    // FSM states
    parameter WAITING   = 3'd0; // waiting for stimulus, watching for false starts
    parameter COUNTING  = 3'd1; // stimulus fired, counting cycles
    parameter RESULT    = 3'd2; // player responded, showing result
    parameter TIMEOUT_S = 3'd3; // player was too slow
    parameter FALSE_S   = 3'd4; // player pressed before stimulus

    reg [2:0]  curr_s; // current state
    reg [15:0] cnt;    // cycle counter, increments every clock in COUNTING

    // best_time initialised to max possible value at power on only
    // this way the first real reaction always gets stored as the best
    // NOT inside always @(posedge clk) so rst doesn't clear it
    initial best_time = 16'hFFFF;

    // sequential block - state transitions and counter
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            // reset round state only - best_time is intentionally preserved
            curr_s   <= WAITING;
            cnt      <= 0;
            reaction <= 0;
        end else begin
            case (curr_s)
                // waiting for stimulus - if response fires here it's a false start
                WAITING: begin
                    cnt <= 0;
                    if (response)       curr_s <= FALSE_S;  // jumped the gun
                    else if (stimulus)  curr_s <= COUNTING; // legitimate start
                end

                // stimulus fired - count cycles until response or timeout
                COUNTING: begin
                    cnt <= cnt + 1;
                    if (response) begin
                        // player responded in time - save the reaction time
                        curr_s   <= RESULT;
                        reaction <= cnt;
                        // update best time if this round was faster
                        if (cnt < best_time)
                            best_time <= cnt;
                    end else if (cnt == TIMEOUT_VAL - 1) begin
                        // took too long - trigger timeout
                        curr_s <= TIMEOUT_S;
                    end
                end

                // sit in terminal states until rst is pressed
                RESULT    : ;
                TIMEOUT_S : ;
                FALSE_S   : ;

                default: curr_s <= WAITING;
            endcase
        end
    end

    // combinational block - drives output flags based on current state
    // all default to 0 so only the relevant flag goes high
    always @(*) begin
        active      = 0;
        timeout     = 0;
        false_start = 0;
        case (curr_s)
            COUNTING  : active      = 1; // timer is running
            TIMEOUT_S : timeout     = 1; // player was too slow
            FALSE_S   : false_start = 1; // player jumped early
        endcase
    end

endmodule