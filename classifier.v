// classifier.v
`timescale 1ns/1ps
module classifier (
    input  wire clk,
    input  wire rst,
    input  wire [31:0] delta_p,
    input  wire [31:0] theta_p,
    input  wire [31:0] alpha_p,
    input  wire [31:0] beta_p,
    input  wire in_valid,
    output reg [2:0] sleep_stage,
    output reg valid
);
    // simple heuristics:
    // - deep sleep N3: high delta relative to total
    // - N2: moderate theta + sleep spindles (we approximate by alpha low, beta low)
    // - Awake: high beta/alpha relative to others
    // - REM: alpha moderate, beta moderate, delta low

    // compute simple totals (avoid overflow)
    reg [63:0] total;
    reg [63:0] d_ratio, th_ratio, a_ratio, b_ratio;

    always @(posedge clk) begin
        if (rst) begin
            sleep_stage <= 3'd5;
            valid <= 0;
            total <= 0;
        end else begin
            valid <= 0;
            if (in_valid) begin
                total <= delta_p + theta_p + alpha_p + beta_p + 1;
                // compute ratios scaled by 1024 to compare without float
                d_ratio  <= (delta_p  * 1024) / total;
                th_ratio <= (theta_p  * 1024) / total;
                a_ratio  <= (alpha_p  * 1024) / total;
                b_ratio  <= (beta_p   * 1024) / total;
                // heuristics (thresholds scaled by 1024)
                if (d_ratio > 600) begin
                    sleep_stage <= 3'd3; // N3
                end else if (th_ratio > 400 && d_ratio > 200) begin
                    sleep_stage <= 3'd2; // N2
                end else if (a_ratio > 300 && b_ratio > 300 && d_ratio < 200) begin
                    sleep_stage <= 3'd4; // REM
                end else if (b_ratio > 350 || a_ratio > 400) begin
                    sleep_stage <= 3'd0; // Awake
                end else begin
                    sleep_stage <= 3'd1; // N1 (light)
                end
                valid <= 1;
            end
        end
    end
endmodule

