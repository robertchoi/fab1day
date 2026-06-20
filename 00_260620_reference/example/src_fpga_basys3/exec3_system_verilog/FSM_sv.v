//------------- Watch Controller -------------
`timescale 1ns / 1ns

module FSM (
    input  logic       Crystal,
    input  logic       nSysReset,
    input  logic [1:0] Buttons,
    output logic       WatchRunning,
    output logic       WatchReset
);

    typedef enum logic [2:0] {
        Zero    = 3'd0,
        Start   = 3'd1,
        Running = 3'd2,
        Stop    = 3'd3,
        Stopped = 3'd4,
        Reset   = 3'd5
    } state_t;

    state_t State, nxtState;

    always_ff @(posedge Crystal or negedge nSysReset) begin
        if (!nSysReset)
            State <= Zero;
        else
            State <= nxtState;
    end

    always_comb begin
        WatchRunning = 1'b0;
        WatchReset   = 1'b0;
        nxtState     = State;

        unique case (State)
            Zero: begin
                if (Buttons[1])
                    nxtState = Start;
            end
            Start: begin
                WatchRunning = 1'b1;
                if (Buttons == 2'b00)
                    nxtState = Running;
            end
            Running: begin
                WatchRunning = 1'b1;
                if (Buttons[1])
                    nxtState = Stop;
            end
            Stop: begin
                if (Buttons == 2'b00)
                    nxtState = Stopped;
            end
            Stopped: begin
                if (Buttons[1])
                    nxtState = Start;
                else if (Buttons[0])
                    nxtState = Reset;
            end
            Reset: begin
                WatchReset = 1'b1;
                if (Buttons == 2'b00)
                    nxtState = Zero;
            end
            default: nxtState = state_t'('x);
        endcase
    end

endmodule
