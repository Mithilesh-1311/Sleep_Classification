// goertzel.v
// Parameterizable Goertzel algorithm for computing single-bin DFT magnitude^2
// Compatible with Verilog-2001 (ModelSim 10.5b)
`timescale 1ns/1ps
module goertzel #(
    parameter integer N = 200,      // window length
    parameter integer K = 5,        // DFT bin index
    parameter integer WIDTH = 32
)(
    input  wire clk,
    input  wire rst,
    input  wire signed [15:0] sample_in,
    input  wire sample_valid,
    output reg  [WIDTH-1:0] mag_sq_out,
    output reg  done
);

    // ------------------------------------------------------------
    // Pre-computed coefficient: 2*cos(2*pi*K/N)
    // We use a 'localparam' to compute this at elaboration time.
    // ------------------------------------------------------------
    localparam real two_cos   = 2.0 * $cos(2.0 * 3.14159265358979323846 * K / N);
    localparam signed [31:0] coeff_q15 = $rtoi(two_cos * (2**15));
    
    integer i; // for Verilog-2001 loops

    // Registers for Goertzel state
    reg signed [47:0] s_prev;
    reg signed [47:0] s_prev2;
    reg [15:0]        sample_count;
    
    // Declare all temporaries up front (Verilog-2001 rule)
    reg signed [63:0] mul;
    reg signed [47:0] s_new;
    reg signed [127:0] sp2, sp22, prod, mag;
    reg signed [WIDTH-1:0] mag_temp;
    
    always @(posedge clk) begin
        if (rst) begin
            s_prev       <= 0;
            s_prev2      <= 0;
            sample_count <= 0;
            mag_sq_out   <= 0;
            done         <= 0;
        end else begin
            done <= 0;
            if (sample_valid) begin
                // Core Goertzel recurrence: s = x + coeff*s_prev - s_prev2
                mul   = s_prev * coeff_q15; // Q1.15 * Q1.15
                s_new = (mul >>> 15) + sample_in - s_prev2;
                s_prev2 <= s_prev;
                s_prev  <= s_new;
                sample_count <= sample_count + 1;
                
                // When N samples received, compute magnitude^2
                if (sample_count + 1 >= N) begin
                    sp2  = s_prev * s_prev;
                    sp22 = s_prev2 * s_prev2;
                    prod = (s_prev * s_prev2 * coeff_q15) >>> 15;
                    mag  = sp2 + sp22 - prod;

                    // Simple scaling / saturation into WIDTH bits
                    if (mag < 0)
                        mag_temp = 0;
                    else if (mag > ((1 << WIDTH) - 1))
                        mag_temp = {WIDTH{1'b1}};
                    else
                        mag_temp = mag[WIDTH-1:0];
                    
                    mag_sq_out   <= mag_temp;
                    done         <= 1;
                    
                    // Reset for next window
                    s_prev       <= 0;
                    s_prev2      <= 0;
                    sample_count <= 0;
                end
            end
        end
    end

endmodule
