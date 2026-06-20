//------------- Watch Controller -------------
`timescale 1ns / 1ns

module FSM (
    Crystal,
    nSysReset,
    Buttons,
    WatchRunning,
    WatchReset
);

parameter Zero    = 0;
parameter Start   = 1;
parameter Running = 2;
parameter Stop    = 3;
parameter Stopped = 4;
parameter Reset   = 5;

input         Crystal;
input         nSysReset;
input  [1:0]  Buttons;
output        WatchRunning;
output        WatchReset;
reg           WatchRunning;
reg           WatchReset;

reg [2:0] State, nxtState;

always @(posedge Crystal or negedge nSysReset)
    if (!nSysReset) State <= Zero;
    else            State <= nxtState;

always @(State or Buttons) begin
    WatchRunning = 0;
    WatchReset   = 0;
    nxtState     = State;
    case (State)
        Zero:
            if (Buttons[1]) nxtState = Start;
        Start: begin
                 WatchRunning = 1;
                 if (!Buttons) nxtState = Running;
               end
        Running: begin
                   WatchRunning = 1;
                   if (Buttons[1]) nxtState = Stop;
                 end
        Stop:
            if (!Buttons) nxtState = Stopped;
        Stopped: begin
                   if (Buttons[1]) nxtState = Start;
                   else if (Buttons[0]) nxtState = Reset;
                 end
        Reset: begin
                 WatchReset = 1;
                 if (!Buttons) nxtState = Zero;
               end
        default: nxtState = 3'bx;
    endcase
end

endmodule
