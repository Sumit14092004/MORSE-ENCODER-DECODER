module tb_top_level;
    reg clk;
    reg reset;
    
    reg [7:0] enc_ascii_in;
    reg enc_valid_in;
    wire enc_ready;
    wire morse_line;
    wire [7:0] dec_ascii_out;
    wire dec_valid_out;

    morse_encoder encoder_inst (.clk(clk), .reset(reset), .ascii_in(enc_ascii_in), .valid_in(enc_valid_in), .morse_out(morse_line), .ready(enc_ready));
    morse_decoder decoder_inst (.clk(clk), .reset(reset), .morse_in(morse_line), .ascii_out(dec_ascii_out), .valid_out(dec_valid_out));

    always #5 clk = ~clk;

    always @(posedge clk) begin
        if (dec_valid_out) $write("%c", dec_ascii_out);
    end

    integer file;
    integer char_read;

    initial begin
        clk = 0; 
        reset = 1;
        enc_ascii_in = 8'h00; 
        enc_valid_in = 0;
        
        #20 reset = 0;
        wait(enc_ready);
        
        file = $fopen("transmission_log.txt", "r");
        if (file == 0) begin
            $display("ERROR: transmission_log.txt not found. Did the Python receiver run?");
            $finish;
        end

        $display("----------------------------------");
        $display("LIVE TRANSMISSION DETECTED...");
        $write("DECODED OUTPUT: ");

        char_read = $fgetc(file);
        
        while (char_read != -1) begin
            // 1. Assign inputs safely on the negative edge to prevent setup/hold violations
            @(negedge clk);
            enc_ascii_in = char_read[7:0];
            enc_valid_in = 1;
            
            // 2. Hold valid_in high for exactly 1 clock cycle
            @(negedge clk);
            enc_valid_in = 0;
            
            // 3. Wait for encoder to finish its transmission
            wait(enc_ready);
            
            // 4. Safely wait exactly 3 clock cycles (the standard inter-character gap)
            repeat(3) @(posedge clk);
            
            char_read = $fgetc(file);
        end

        $fclose(file);
        
        // Wait long enough for the final 7T idle gap to trigger the decoder's end-of-word
        #150; 
        $display("\nTRANSMISSION COMPLETE.");
        $display("----------------------------------");
        $finish;
    end
endmodule
