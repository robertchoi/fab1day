////////////////////////////////////////////////////////////////////////////////
//  Header
////////////////////////////////////////////////////////////////////////////////
//  Title       : counter_2bit (commented version)
//  Designer    : kcmin@gonogochips.com
//  Company     :
//  Description : 2-bit synchronous counter with enable control.
//                Increments an internal 2-bit register on each enabled
//                clock cycle and drives a single-bit output that reflects
//                whether the counter value is non-zero (OR reduction).
//  History     :
//      - <2025.03.01> Initial version
//      - <2025.06.01> 2'nd version
//      - <2026.01.01> 3'rd ver. - synchronizer input
//      - <2026.06.16> Added English comments (AI-assisted)
//
////////////////////////////////////////////////////////////////////////////////

////////////////////////////////////////////////////////////
// Counter width macro definitions (shared across counter modules)
`define CNT_8    8   // 8-bit counter width
`define CNT_4    4   // 4-bit counter width
`define CNT_3    3   // 3-bit counter width
`define CNT_2    2   // 2-bit counter width (used in this module)
////////////////////////////////////////////////////////////

// 2-bit synchronous counter module
// Counts from 0 to 3 and wraps back to 0 when enable is active.
module counter_2bit (
    i_sys_clock,      // System clock input
    i_sys_reset_n,    // Active-low asynchronous reset

    i_TM,             // Test mode input (reserved, not used in logic)
    i_en,             // Counter enable; high allows increment on clock edge

    o_div_cnt         // Output flag: 1 when counter value is non-zero, else 0
);

//----------------------------------------------------------
// Clock and reset ports
//----------------------------------------------------------
input  i_sys_clock;    // Rising edge triggers synchronous logic
input  i_sys_reset_n;  // When low, resets internal counter to zero

//----------------------------------------------------------
// Control input ports
//----------------------------------------------------------
input  i_TM;           // Test mode select (no functional connection in this design)
input  i_en;           // Enable gate for counter increment

//----------------------------------------------------------
// Output port
//----------------------------------------------------------
output o_div_cnt;      // Logical OR of all counter bits (activity indicator)

//----------------------------------------------------------
// Internal signals
//----------------------------------------------------------
wire   o_div_cnt;                    // Continuous assignment to output port
reg    [`CNT_2-1:0] div_cnt;         // 2-bit internal counter register (range 0..3)


//----------------------------------------------------------
// Enable synchronizer (disabled in current design)
// Two-stage flip-flop synchronizer would align i_en to i_sys_clock
// domain before feeding the counter logic. Commented out for now.
//----------------------------------------------------------
//reg    sync_d1_enable, sync_d2_enable;
//wire   sync_enable = sync_d2_enable;
//always @(posedge i_sys_clock or negedge i_sys_reset_n) begin
//  if (!i_sys_reset_n) begin
//    sync_d1_enable <= 1'b0;
//    sync_d2_enable <= 1'b0;
//  end
//  else begin
//    sync_d1_enable <= i_en;
//    sync_d2_enable <= sync_d1_enable;
//  end
//end


//----------------------------------------------------------
// Counter logic
// - Reset asynchronously clears div_cnt to 0
// - When enabled, increment on each rising clock edge
// - When disabled, hold the current counter value
//----------------------------------------------------------
always @(posedge i_sys_clock or negedge i_sys_reset_n) begin
  if (!i_sys_reset_n)
    div_cnt <= `CNT_2'h0;           // Async reset: clear counter
  else if (i_en)
    div_cnt <= div_cnt + 1;         // Enabled: increment (wraps at 2-bit boundary)
  else
    div_cnt <= div_cnt;             // Disabled: retain current value
end

// Drive output high whenever any counter bit is set (div_cnt != 0)
assign o_div_cnt = |div_cnt;


endmodule

////////////////////////////////////////////////////////////
// Undefine macros to avoid leaking into subsequent compilation units
`undef CNT_8
`undef CNT_4
`undef CNT_3
`undef CNT_2
////////////////////////////////////////////////////////////
