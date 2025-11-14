// fir_bandpass.v
// Simple direct-form FIR filter (symmetric coefficients)
// Compatible with Verilog-2001 (ModelSim 10.5b)
`timescale 1ns/1ps
module fir_bandpass #(
    parameter integer TAPS = 21
)(
    input  wire clk,
    input  wire rst,
    input  wire signed [15:0] in_sample,
    output reg  signed [15:0] out_sample
);
    localparam MID = (TAPS-1)/2;
    integer i;

    // Shift register for previous samples
    reg signed [15:0] shift_reg [0:TAPS-1];
    
    // FIR coefficients (Q1.15) - placeholder example values
    reg signed [15:0] coef [0:TAPS-1];
    
    // Declare accumulators and intermediate registers outside always
    reg signed [63:0] acc;
    reg signed [31:0] acc_shift;
    
    initial begin
        // Example coefficients for ~1-30Hz @200Hz
        coef[0]  = -16;
        coef[1]  = -32;  coef[2]  = 0;
        coef[3]  = 128;  coef[4]  = 256;  coef[5]  = 192;
        coef[6]  = -64;  coef[7]  = -384; coef[8]  = -512;
        coef[9]  = -256; coef[10] = 2048;
        coef[11] = -256;
        coef[12] = -512; coef[13] = -384; coef[14] = -64;
        coef[15] = 192;  coef[16] = 256;
        coef[17] = 128;
        coef[18] = 0;    coef[19] = -32;  coef[20] = -16;
    end

    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < TAPS; i = i + 1)
                shift_reg[i] <= 0;
            out_sample <= 0;
        end else begin
            // Shift samples
            for (i = TAPS - 1; i > 0; i = i - 1)
                shift_reg[i] <= shift_reg[i - 1];
            shift_reg[0] <= in_sample;

            // Multiply and accumulate
            acc = 0;
            for (i = 0; i < TAPS; i = i + 1)
                acc = acc + (shift_reg[i] * coef[i]);
            // 16x16->32-bit multiply

            // Scale from Q2.30 to Q1.15
            acc_shift = acc >>> 15;
            
            // Saturation logic
            if (acc_shift > 32767)
                out_sample <= 16'sh7FFF;
            else if (acc_shift < -32768)
                out_sample <= 16'sh8000;
            else
                out_sample <= acc_shift[15:0];
        end
    end

endmodule
