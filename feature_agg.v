// feature_agg.v
// Aggregates band powers using multiple Goertzel blocks for a sliding window
`timescale 1ns/1ps
module feature_agg #(
    parameter SAMPLE_RATE_HZ = 200,
    parameter WINDOW_LEN = 200  // samples per window (1 second default)
)(
    input  wire clk,
    input  wire rst,
    input  wire signed [15:0] in_sample,
    output reg [31:0] delta_power,
    output reg [31:0] theta_power,
    output reg [31:0] alpha_power,
    output reg [31:0] beta_power,
    output reg valid
);
    // Windowing: feed WINDOW_LEN samples into multiple goertzel instances
    // To keep resources moderate we compute a few representative bins per band
    localparam N = WINDOW_LEN;
    
    // For each band choose a K that lies in the midband freq:
    // Delta: 1-4 Hz -> choose 2 Hz -> K = round(2*N/fs)
    // Theta: 4-8 Hz -> choose 6 Hz
    // Alpha: 8-13 Hz -> choose 10.5 Hz -> 11
    // Beta: 13-30 Hz -> choose 20 Hz
    localparam integer K_DELTA = (2 * N) / SAMPLE_RATE_HZ;   // ~2Hz
    localparam integer K_THETA = (6 * N) / SAMPLE_RATE_HZ;   // ~6Hz
    localparam integer K_ALPHA = (11 * N) / SAMPLE_RATE_HZ;  // ~11Hz
    localparam integer K_BETA  = (20 * N) / SAMPLE_RATE_HZ;  // ~20Hz

    reg sample_valid;
    reg [15:0] sample_ctr;
    
    // instantiate goertzel blocks
    wire [31:0] g_delta_power, g_theta_power, g_alpha_power, g_beta_power;
    wire g_delta_done, g_theta_done, g_alpha_done, g_beta_done;
    
    goertzel #(.N(N), .K(K_DELTA)) u_g_delta (.clk(clk), .rst(rst), .sample_in(in_sample), .sample_valid(sample_valid), .mag_sq_out(g_delta_power), .done(g_delta_done));
    goertzel #(.N(N), .K(K_THETA)) u_g_theta (.clk(clk), .rst(rst), .sample_in(in_sample), .sample_valid(sample_valid), .mag_sq_out(g_theta_power), .done(g_theta_done));
    goertzel #(.N(N), .K(K_ALPHA)) u_g_alpha (.clk(clk), .rst(rst), .sample_in(in_sample), .sample_valid(sample_valid), .mag_sq_out(g_alpha_power), .done(g_alpha_done));
    
    // THIS LINE IS NOW FIXED:
    goertzel #(.N(N), .K(K_BETA))  u_g_beta  (.clk(clk), .rst(rst), .sample_in(in_sample), .sample_valid(sample_valid), .mag_sq_out(g_beta_power),  .done(g_beta_done));
    
    always @(posedge clk) begin
        if (rst) begin
            sample_ctr <= 0;
            sample_valid <= 0;
            delta_power <= 0;
            theta_power <= 0;
            alpha_power <= 0;
            beta_power <= 0;
            valid <= 0;
        end else begin
            // we assert sample_valid for every sample so that each Goertzel receives samples
            sample_valid <= 1;
            sample_ctr <= sample_ctr + 1;
            valid <= 0;
            
            // when all done (they will finish in same cycle after N samples) latch outputs
            if (g_delta_done && g_theta_done && g_alpha_done && g_beta_done) begin
                delta_power <= g_delta_power;
                theta_power <= g_theta_power;
                alpha_power <= g_alpha_power;
                beta_power <= g_beta_power;
                valid <= 1;
            end
        end
    end

endmodule
