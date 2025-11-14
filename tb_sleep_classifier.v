// tb_eeg_dsp_top.v
// Testbench for the full EEG DSP pipeline
`timescale 1ns/1ps

module tb_eeg_dsp_top;

    // Inputs
    reg clk;
    reg rst;
    reg signed [15:0] in_sample_raw;

    // Outputs
    wire [31:0] delta_power;
    wire [31:0] theta_power;
    wire [31:0] alpha_power;
    wire [31:0] beta_power;
    wire valid;

    // Instantiate the Unit Under Test (UUT)
    eeg_dsp_top uut (
        .clk(clk), 
        .rst(rst), 
        .in_sample_raw(in_sample_raw), 
        .delta_power(delta_power), 
        .theta_power(theta_power), 
        .alpha_power(alpha_power), 
        .beta_power(beta_power), 
        .valid(valid)
    );

    // Clock generation (100ns period = 10MHz clock for simulation)
    initial begin
        clk = 0;
        forever #50 clk = ~clk;
    end

    // Test signal generation
    integer i = 0;
    real    t = 0;
    real    fs = 200.0;
    real    f1 = 10.0;  // 10 Hz (Alpha)
    real    f2 = 50.0;  // 50 Hz (Noise)
    real    pi = 3.14159265;
    real    sig;
    
    initial begin
        // Initialize Inputs
        rst = 1;
        in_sample_raw = 0;
        i = 0;
        t = 0;
        
        // Wait 100 ns for global reset
        #100;
        rst = 0;
        
        // Start generating samples
        // Run for 3 windows (3 * 200 = 600 samples)
        for (i = 0; i < 600; i = i + 1) begin
            // Generate the sine wave signal
            // sin(2*pi*f*t). t = i / fs
            t = i / fs;
            // Q1.15 amplitude (e.g., 16384 is 0.5)
            // Signal 1: 10Hz at 0.5 amplitude
            // Signal 2: 50Hz at 0.4 amplitude
            sig = 16384.0 * $sin(2.0 * pi * f1 * t) + 13107.0 * $sin(2.0 * pi * f2 * t);
            
            in_sample_raw = $rtoi(sig);
            
            // Wait for 1 sample period (in simulation time)
            // We'll just wait 10 clock cycles per sample
            repeat(10) @(posedge clk);
        end
        
        // Stop simulation
        $display("Simulation finished after 600 samples.");
        $stop;
    end
    
    // Monitor for the output
    always @(posedge clk) begin
        if (valid) begin
            $display("-------------------------------------------");
            $display("OUTPUT VALID at time %t", $time);
            $display("Delta Power: %d", delta_power);
            $display("Theta Power: %d", theta_power);
            $display("Alpha Power: %d (<<< EXPECTED HIGH)", alpha_power);
            $display("Beta Power:  %d", beta_power);
            $display("-------------------------------------------");
        end
    end

endmodule
