// dc_block.v
// Single-pole high-pass filter: y[n] = x[n] - x[n-1] + alpha * y[n-1]
// All Q1.15 fixed-point arithmetic
`timescale 1ns/1ps
module dc_block (
    input  wire              clk,
    input  wire              rst,
    input  wire signed [15:0] in_sample,
    output reg  signed [15:0] out_sample
);
    parameter signed [15:0] ALPHA = 16'sh0CCC; // ~0.1 in Q1.15

    // ------------------------------------------------------------
    // Declare everything up front (required for Verilog-2001)
    // ------------------------------------------------------------
    reg signed [15:0]  x_prev;
    reg signed [31:0]  y_prev;    // previous output in higher precision
    reg signed [31:0]  term;
    reg signed [31:0]  y_next;
    reg signed [31:0]  temp_out;
    // ------------------------------------------------------------
    // Sequential logic
    // ------------------------------------------------------------
    always @(posedge clk) begin
        if (rst) begin
            x_prev    <= 0;
            y_prev    <= 0;
            out_sample <= 0;
        end else begin
            // y[n] = x[n] - x[n-1] + alpha*y[n-1]
            term   = in_sample - x_prev; // difference
            y_next = (term <<< 15) + ((y_prev * ALPHA) >>> 15);
            
            // scale back to Q1.15 and saturate
            temp_out = y_next >>> 15;
            
            if (temp_out > 32767)
                out_sample <= 16'sh7FFF;
            else if (temp_out < -32768)
                out_sample <= 16'sh8000;
            else
                out_sample <= temp_out[15:0];
            
            // update registers
            y_prev <= y_next;
            x_prev <= in_sample;
        end
    end

endmodule
