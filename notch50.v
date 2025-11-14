// notch50.v
// 2nd-order IIR notch filter centred at 50 Hz (for fs = 200 Hz)
// Direct-Form I, Q1.15 fixed-point arithmetic
`timescale 1ns/1ps
module notch50 (
    input  wire              clk,
    input  wire              rst,
    input  wire signed [15:0] in_sample,
    output reg  signed [15:0] out_sample
);

    // ------------------------------------------------------------
    // Coefficients (Corrected for 50Hz @ 200Hz, r=0.95)
    // ------------------------------------------------------------
    // Filter Design: 
    // fs = 200, f0 = 50. w0 = 2*pi*50/200 = pi/2. cos(w0) = 0.
    // H(z) = G * (1 + z^-2) / (1 + r^2*z^-2)
    // Let r = 0.95 (sharp notch), r^2 = 0.9025
    // Let G = (1+r^2)/2 = 0.95125 (to normalize gain)
    //
    // Q1.15 values:
    // b0 = G * 32768 = 31170
    // b1 = 0
    // b2 = G * 32768 = 31170
    // a1 = 0
    // a2 = r^2 * 32768 = 29573

    parameter signed [15:0] b0 = 16'sh79C2; // 31170 (~0.95125)
    parameter signed [15:0] b1 = 16'sh0000; // 0.0
    parameter signed [15:0] b2 = 16'sh79C2; // 31170 (~0.95125)
    parameter signed [15:0] a1 = 16'sh0000; // 0.0
    parameter signed [15:0] a2 = 16'sh7385; // 29573 (~0.9025)

    // ------------------------------------------------------------
    // State registers
    // ------------------------------------------------------------
    reg signed [15:0] x1, x2;
    reg signed [31:0] y1, y2;

    // declare temporaries OUTSIDE procedural block
    reg signed [63:0] acc;
    reg signed [31:0] yout;

    // ------------------------------------------------------------
    // Sequential process
    // ------------------------------------------------------------
    always @(posedge clk) begin
        if (rst) begin
            x1 <= 0;
            x2 <= 0;
            y1 <= 0;
            y2 <= 0;
            out_sample <= 0;
        end else begin
            // core biquad equation:
            // y[n] = b0*x[n] + b1*x[n-1] + b2*x[n-2]
            //        - a1*y[n-1] - a2*y[n-2]
            acc  = 0;
            acc  = acc + (in_sample * b0);
            acc  = acc + (x1 * b1);
            acc  = acc + (x2 * b2);
            // Note: a1 is zero, but we keep the form
            acc  = acc - ((y1 * a1) >>> 15);
            acc  = acc - ((y2 * a2) >>> 15);
            
            // scale back to Q1.15
            yout = acc >>> 15;
            
            // update state
            x2 <= x1;
            x1 <= in_sample;
            y2 <= y1;
            y1 <= yout;

            // saturate to 16 bit
            if (yout > 32767)
                out_sample <= 16'sh7FFF;
            else if (yout < -32768)
                out_sample <= 16'sh8000;
            else
                out_sample <= yout[15:0];
        end
    end
endmodule// notch50.v
// 2nd-order IIR notch filter centred at 50 Hz (for fs = 200 Hz)
// Direct-Form I, Q1.15 fixed-point arithmetic
`timescale 1ns/1ps
module notch50 (
    input  wire              clk,
    input  wire              rst,
    input  wire signed [15:0] in_sample,
    output reg  signed [15:0] out_sample
);

    // ------------------------------------------------------------
    // Coefficients (Corrected for 50Hz @ 200Hz, r=0.95)
    // ------------------------------------------------------------
    // Filter Design: 
    // fs = 200, f0 = 50. w0 = 2*pi*50/200 = pi/2. cos(w0) = 0.
    // H(z) = G * (1 + z^-2) / (1 + r^2*z^-2)
    // Let r = 0.95 (sharp notch), r^2 = 0.9025
    // Let G = (1+r^2)/2 = 0.95125 (to normalize gain)
    //
    // Q1.15 values:
    // b0 = G * 32768 = 31170
    // b1 = 0
    // b2 = G * 32768 = 31170
    // a1 = 0
    // a2 = r^2 * 32768 = 29573

    parameter signed [15:0] b0 = 16'sh79C2; // 31170 (~0.95125)
    parameter signed [15:0] b1 = 16'sh0000; // 0.0
    parameter signed [15:0] b2 = 16'sh79C2; // 31170 (~0.95125)
    parameter signed [15:0] a1 = 16'sh0000; // 0.0
    parameter signed [15:0] a2 = 16'sh7385; // 29573 (~0.9025)

    // ------------------------------------------------------------
    // State registers
    // ------------------------------------------------------------
    reg signed [15:0] x1, x2;
    reg signed [31:0] y1, y2;

    // declare temporaries OUTSIDE procedural block
    reg signed [63:0] acc;
    reg signed [31:0] yout;

    // ------------------------------------------------------------
    // Sequential process
    // ------------------------------------------------------------
    always @(posedge clk) begin
        if (rst) begin
            x1 <= 0;
            x2 <= 0;
            y1 <= 0;
            y2 <= 0;
            out_sample <= 0;
        end else begin
            // core biquad equation:
            // y[n] = b0*x[n] + b1*x[n-1] + b2*x[n-2]
            //        - a1*y[n-1] - a2*y[n-2]
            acc  = 0;
            acc  = acc + (in_sample * b0);
            acc  = acc + (x1 * b1);
            acc  = acc + (x2 * b2);
            // Note: a1 is zero, but we keep the form
            acc  = acc - ((y1 * a1) >>> 15);
            acc  = acc - ((y2 * a2) >>> 15);
            
            // scale back to Q1.15
            yout = acc >>> 15;
            
            // update state
            x2 <= x1;
            x1 <= in_sample;
            y2 <= y1;
            y1 <= yout;

            // saturate to 16 bit
            if (yout > 32767)
                out_sample <= 16'sh7FFF;
            else if (yout < -32768)
                out_sample <= 16'sh8000;
            else
                out_sample <= yout[15:0];
        end
    end
endmodule
