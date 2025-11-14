
`timescale 1ns/1ps
module eeg_dsp_top (
    input  wire clk,
    input  wire rst,
    input  wire signed [15:0] in_sample_raw,
    
    output reg [31:0] delta_power,
    output reg [31:0] theta_power,
    output reg [31:0] alpha_power,
    output reg [31:0] beta_power,
    output reg valid
);

    wire signed [15:0] s_dc_blocked;
    wire signed [15:0] s_notched;
    wire signed [15:0] s_bandpassed;
    
    
    wire              w_valid;
    wire [31:0]       w_delta_power;
    wire [31:0]       w_theta_power;
    wire [31:0]       w_alpha_power;
    wire [31:0]       w_beta_power;
    


    dc_block u_dc_block (
        .clk(clk), .rst(rst),
        .in_sample(in_sample_raw),
        .out_sample(s_dc_blocked)
    );

    
    notch50 u_notch50 (
        .clk(clk), .rst(rst),
        .in_sample(s_dc_blocked),
        .out_sample(s_notched)
    );

   
    fir_bandpass #(.TAPS(21)) u_fir_bandpass (
        .clk(clk), .rst(rst),
        .in_sample(s_notched),
        .out_sample(s_bandpassed)
    );

    
    feature_agg #(.SAMPLE_RATE_HZ(200), .WINDOW_LEN(200)) u_feature_agg (
        .clk(clk), .rst(rst),
        .in_sample(s_bandpassed),
        .delta_power(w_delta_power),
        .theta_power(w_theta_power),
        .alpha_power(w_alpha_power),
        .beta_power(w_beta_power),
        .valid(w_valid)
    );

    
    always @(posedge clk) begin
        if (rst) begin
            valid <= 0;
            delta_power <= 0;
            theta_power <= 0;
            alpha_power <= 0;
            beta_power  <= 0;
        end else begin
            
            valid <= w_valid;
            if (w_valid) begin
                delta_power <= w_delta_power;
                theta_power <= w_theta_power;
                alpha_power <= w_alpha_power;
                beta_power  <= w_beta_power;
            end
        end
    end
    

endmodule
