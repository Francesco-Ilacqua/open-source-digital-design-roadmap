// Simple three-state controller FSM.
// A start pulse moves IDLE -> BUSY. A done_i pulse moves BUSY -> DONE.
// DONE returns to IDLE on the next clock. Outputs are Moore-style.
module fsm (
    input  logic clk,
    input  logic rst,       // synchronous, active-high
    input  logic start,
    input  logic done_i,
    output logic busy,
    output logic done
);

    typedef enum logic [1:0] {
        IDLE,
        BUSY_STATE,
        DONE_STATE
    } state_t;

    state_t state, next_state;

    always_ff @(posedge clk) begin
        if (rst)
            state <= IDLE;
        else
            state <= next_state;
    end

    always_comb begin
        next_state = state;

        case (state)
            IDLE:       if (start) next_state = BUSY_STATE;
            BUSY_STATE: if (done_i) next_state = DONE_STATE;
            DONE_STATE:             next_state = IDLE;
            default:                next_state = IDLE;
        endcase
    end

    always_comb begin
        busy = (state == BUSY_STATE);
        done = (state == DONE_STATE);
    end

endmodule
