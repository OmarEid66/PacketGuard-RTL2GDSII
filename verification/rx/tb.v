`timescale 1ns/1ps

module tb_rx;

    reg         clk;
    reg         rst_n;
    reg  [14:0] rx_link_in;
    wire [10:0] rx_data;
    wire        rx_valid;
    wire        rx_error;

    reg [14:0] hdr, pay;

    integer         fd;
    integer         n_read;
    integer         matlab_cycles;
    integer         errors;
    reg [8*128-1:0] vec_path;
    reg [14:0]      v_link_in;
    reg             v_exp_valid;
    reg             v_exp_error;
    reg [10:0]      v_exp_data;

    rx dut (
        .clk        (clk),
        .rst_n      (rst_n),
        .rx_link_in (rx_link_in),
        .rx_data    (rx_data),
        .rx_valid   (rx_valid),
        .rx_error   (rx_error)
    );

    initial clk = 1'b0;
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
        rx_link_in    = 15'h0000;
        rst_n         = 1'b0;
        matlab_cycles = 0;
        errors        = 0;
        #22 rst_n = 1'b1;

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
            $display("ERROR: Could not open rx_vectors.hex");
            errors = errors + 1;
        end else begin
            @(negedge clk);
            while (!$feof(fd)) begin
                n_read = $fscanf(fd, "%h %h %h %h\n", v_link_in, v_exp_valid, v_exp_error, v_exp_data);
                if (n_read == 4) begin
                    matlab_cycles = matlab_cycles + 1;
                    rx_link_in = v_link_in;
                    @(negedge clk);
                    if (rx_valid !== v_exp_valid || rx_error !== v_exp_error || rx_data !== v_exp_data) begin
                        errors = errors + 1;
                        $display("FAIL MATLAB[%0d] in=%h: exp v=%b e=%b d=%h, got v=%b e=%b d=%h",
                                 matlab_cycles, v_link_in,
                                 v_exp_valid, v_exp_error, v_exp_data,
                                 rx_valid, rx_error, rx_data);
                    end
                end
            end
            $fclose(fd);
        end

        $display("======================================");
        $display(" MATLAB Cycles : %0d", matlab_cycles);
        $display(" Errors        : %0d", errors);
        if (errors == 0)
            $display(" STATUS : TEST PASSED");
        else
            $display(" STATUS : TEST FAILED");
        $display("======================================");

        #20 $finish;
    end

endmodule
