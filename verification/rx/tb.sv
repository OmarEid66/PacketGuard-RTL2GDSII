//==============================================================================
// Testbench   : tb_rx
// Project     : PacketGuard-RTL2GDSII
// Description : Verification testbench for the RX module (RX.v), combining
//               directed sanity checks with automated cycle-by-cycle
//               verification against MATLAB golden vectors (rx_vectors.hex).
//==============================================================================

`timescale 1ns/1ps

module tb_rx;

    reg         clk = 0;
    reg         rst_n;
    reg  [14:0] rx_link_in;
    wire [10:0] rx_data;
    wire        rx_valid;
    wire        rx_error;

    reg [14:0] hdr, pay;

    int unsigned matlab_cycles;
    int unsigned matlab_errors;

    rx dut (
        .clk        (clk),
        .rst_n      (rst_n),
        .rx_link_in (rx_link_in),
        .rx_data    (rx_data),
        .rx_valid   (rx_valid),
        .rx_error   (rx_error)
    );

    always #5 clk = ~clk;

    function [14:0] encode;
        input [10:0] d;
        begin
            encode = {d,
                d[0]^d[1]^d[2]^d[4]^d[6]^d[7]^d[10],
                d[2]^d[3]^d[4]^d[5]^d[7]^d[9]^d[10],
                d[1]^d[2]^d[3]^d[4]^d[6]^d[8]^d[9],
                d[0]^d[1]^d[2]^d[3]^d[5]^d[7]^d[8]};
        end
    endfunction

    initial begin
        string       vec_path;
        int          fd;
        int          n_read;
        logic [14:0] v_link_in;
        logic        v_exp_valid;
        logic        v_exp_error;
        logic [10:0] v_exp_data;

        rx_link_in    = 15'h0000;
        rst_n         = 0;
        matlab_cycles = 0;
        matlab_errors = 0;
        #22 rst_n = 1;

        hdr = encode(11'h7EB);
        pay = encode(11'h123);

        // ---------------- 1. Clean packet (2 negedges) ----------------
        @(negedge clk) rx_link_in = hdr;
        @(negedge clk) rx_link_in = pay;
        $display("[header ok ] valid=%b (exp 1)", rx_valid);
        @(negedge clk) rx_link_in = 15'h0000;
        $display("[clean     ] valid=%b error=%b data=%h (exp 1 0 123)", rx_valid, rx_error, rx_data);

        // ---------------- 2. 1-bit error in header (1 negedge) --------
        @(negedge clk) rx_link_in = hdr ^ 15'h0001;
        @(negedge clk) rx_link_in = 15'h0000;
        $display("[hdr 1-bit ] valid=%b error=%b (exp 0 1)", rx_valid, rx_error);

        // ---------------- 3. 1-bit error in payload (2 negedges) ------
        @(negedge clk) rx_link_in = hdr;
        @(negedge clk) rx_link_in = pay ^ 15'h0040;
        @(negedge clk) rx_link_in = 15'h0000;
        $display("[pay 1-bit ] valid=%b error=%b (exp 0 1)", rx_valid, rx_error);

        // ---------------- 4. 2-bit error in header (1 negedge) --------
        @(negedge clk) rx_link_in = hdr ^ 15'h0003;
        @(negedge clk) rx_link_in = 15'h0000;
        $display("[hdr 2-bit ] valid=%b error=%b (exp 0 1)", rx_valid, rx_error);

        // ---------------- 5. 2-bit error in payload (2 negedges) ------
        @(negedge clk) rx_link_in = hdr;
        @(negedge clk) rx_link_in = pay ^ 15'h0210;
        @(negedge clk) rx_link_in = 15'h0000;
        $display("[pay 2-bit ] valid=%b error=%b (exp 0 1)", rx_valid, rx_error);

        // ---------------- 6. Payload == header (2 negedges) -----------
        @(negedge clk) rx_link_in = hdr;
        @(negedge clk) rx_link_in = hdr;
        @(negedge clk) rx_link_in = 15'h0000;
        $display("[pay==hdr  ] valid=%b error=%b data=%h (exp 1 0 7eb)", rx_valid, rx_error, rx_data);
        @(negedge clk);
        $display("[after     ] valid=%b error=%b (exp 0 0, no false trigger)", rx_valid, rx_error);

        // ---------------- 7. Automated MATLAB Golden Vector Check -----
        @(negedge clk);
        rst_n      = 1'b0;
        rx_link_in = 15'h0000;
        repeat (2) @(negedge clk);
        rst_n = 1'b1;

        if ($value$plusargs("VEC_FILE=%s", vec_path)) begin
            fd = $fopen(vec_path, "r");
        end else begin
            vec_path = "matlab/vectors/rx_vectors.hex";
            fd = $fopen(vec_path, "r");
            if (fd == 0) begin
                vec_path = "../../matlab/vectors/rx_vectors.hex";
                fd = $fopen(vec_path, "r");
            end
        end

        if (fd == 0) begin
            $fatal(1, "Could not open MATLAB RX vector file (tried matlab/vectors/rx_vectors.hex and ../../matlab/vectors/rx_vectors.hex).");
        end

        @(negedge clk);
        while (!$feof(fd)) begin
            n_read = $fscanf(fd, "%h %h %h %h\n", v_link_in, v_exp_valid, v_exp_error, v_exp_data);
            if (n_read == 4) begin
                matlab_cycles++;
                rx_link_in = v_link_in;
                @(negedge clk);
                if (rx_valid !== v_exp_valid || rx_error !== v_exp_error || rx_data !== v_exp_data) begin
                    matlab_errors++;
                    $error("[%0t] MATLAB_RX[%0d] FAIL (in=15'h%04h): exp valid=%b err=%b data=11'h%03h, got valid=%b err=%b data=11'h%03h",
                           $time, matlab_cycles, v_link_in,
                           v_exp_valid, v_exp_error, v_exp_data,
                           rx_valid, rx_error, rx_data);
                end
            end
        end
        $fclose(fd);

        $display("=================================================================");
        $display(" MATLAB RX Vector File : %s", vec_path);
        $display(" Cycles Verified       : %0d", matlab_cycles);
        $display(" Errors                : %0d", matlab_errors);
        if (matlab_errors == 0) begin
            $display(" STATUS                : TEST PASSED");
        end else begin
            $display(" STATUS                : TEST FAILED");
        end
        $display("=================================================================");

        if (matlab_errors != 0) begin
            $fatal(1, "RX testbench MATLAB comparison failed with %0d error(s).", matlab_errors);
        end

        #20 $finish;
    end

endmodule
