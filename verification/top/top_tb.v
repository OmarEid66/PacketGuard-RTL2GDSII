`timescale 1ns/1ps

module top_tb;

    reg         clk;
    reg         rst_n;
    reg         tx_start;
    reg  [10:0] tx_data_i;
    wire        tx_busy;
    wire [14:0] tx_link_out;
    reg  [14:0] err_mask;
    wire [14:0] rx_link_in;
    wire [10:0] rx_data;
    wire        rx_valid;
    wire        rx_error;

    localparam [14:0] IDLE_WORD = 15'h0000;
    localparam [14:0] HDR_WORD  = 15'h7EBE;

    // Loopback channel with optional bit-error injection
    assign rx_link_in = tx_link_out ^ err_mask;

    integer errors;
    integer packets;
    integer fd;
    integer n_read;
    integer matlab_cyc;

    reg [8*128-1:0] vec_path;
    reg             v_start;
    reg [10:0]      v_data;
    reg [14:0]      v_err_mask;
    reg             v_exp_tx_busy;
    reg [14:0]      v_exp_tx_link;
    reg [14:0]      v_exp_rx_link;
    reg             v_exp_rx_valid;
    reg             v_exp_rx_error;
    reg [10:0]      v_exp_rx_data;
    reg             have_prev_rx;
    reg             prev_rx_valid;
    reg             prev_rx_error;
    reg [10:0]      prev_rx_data;

    transceiver_top dut (
        .clk         (clk),
        .rst_n       (rst_n),
        .tx_start    (tx_start),
        .tx_data_i   (tx_data_i),
        .tx_busy     (tx_busy),
        .tx_link_out (tx_link_out),
        .rx_link_in  (rx_link_in),
        .rx_data     (rx_data),
        .rx_valid    (rx_valid),
        .rx_error    (rx_error)
    );

    initial clk = 1'b0;
    always #5 clk = ~clk;

    function [14:0] encode_word;
        input [10:0] d;
        reg [3:0] p;
        begin
            p[3] = d[0] ^ d[1] ^ d[2] ^ d[4] ^ d[6] ^ d[7] ^ d[10];
            p[2] = d[2] ^ d[3] ^ d[4] ^ d[5] ^ d[7] ^ d[9] ^ d[10];
            p[1] = d[1] ^ d[2] ^ d[3] ^ d[4] ^ d[6] ^ d[8] ^ d[9];
            p[0] = d[0] ^ d[1] ^ d[2] ^ d[3] ^ d[5] ^ d[7] ^ d[8];
            encode_word = {d, p};
        end
    endfunction

    task check_rx;
        input        exp_valid;
        input        exp_error;
        input [10:0] exp_data;
        input        check_data;
        begin
            if (rx_valid !== exp_valid || rx_error !== exp_error) begin
                errors = errors + 1;
                $display("FAIL RX @ %0t: exp valid=%b err=%b, got valid=%b err=%b",
                         $time, exp_valid, exp_error, rx_valid, rx_error);
            end
            if (check_data && rx_data !== exp_data) begin
                errors = errors + 1;
                $display("FAIL DATA @ %0t: exp %h, got %h", $time, exp_data, rx_data);
            end
        end
    endtask

    task reset_dut;
        begin
            rst_n     = 1'b0;
            tx_start  = 1'b0;
            tx_data_i = 11'h000;
            err_mask  = 15'h0000;
            repeat (2) @(negedge clk);
            check_rx(1'b0, 1'b0, 11'h000, 1'b1);
            rst_n = 1'b1;
            @(negedge clk);
        end
    endtask

    task run_packet;
        input [10:0] data;
        input [14:0] hdr_err;
        input [14:0] pay_err;
        begin
            @(negedge clk);
            tx_start  = 1'b1;
            tx_data_i = data;
            err_mask  = 15'h0000;

            // TX drives header; inject header error mask for RX
            @(negedge clk);
            if (tx_busy !== 1'b1 || tx_link_out !== HDR_WORD) begin
                errors = errors + 1;
                $display("FAIL TX HDR @ %0t", $time);
            end
            tx_start  = 1'b0;
            tx_data_i = 11'h000;
            err_mask  = hdr_err;

            // TX drives payload; RX checks header; inject payload error mask
            @(negedge clk);
            if (tx_busy !== 1'b1 || tx_link_out !== encode_word(data)) begin
                errors = errors + 1;
                $display("FAIL TX PAY @ %0t", $time);
            end
            if (hdr_err == 15'h0000)
                check_rx(1'b1, 1'b0, 11'h000, 1'b0);
            else
                check_rx(1'b0, 1'b1, 11'h000, 1'b0);
            err_mask = pay_err;

            // TX returns to idle; RX checks payload
            @(negedge clk);
            err_mask = 15'h0000;
            if (tx_busy !== 1'b0 || tx_link_out !== IDLE_WORD) begin
                errors = errors + 1;
                $display("FAIL TX IDLE @ %0t", $time);
            end
            if (hdr_err == 15'h0000) begin
                if (pay_err == 15'h0000)
                    check_rx(1'b1, 1'b0, data, 1'b1);
                else
                    check_rx(1'b0, 1'b1, 11'h000, 1'b0);
            end else begin
                check_rx(1'b0, 1'b0, 11'h000, 1'b0);
            end

            // Extra idle cycle to confirm no false re-triggering
            @(negedge clk);
            check_rx(1'b0, 1'b0, 11'h000, 1'b0);
            packets = packets + 1;
        end
    endtask

    initial begin
        $dumpfile("top_tb.vcd");
        $dumpvars(0);

        errors     = 0;
        packets    = 0;
        matlab_cyc = 0;

        $display("--- Top-Level Transceiver Testbench Started ---");

        // 1. Reset and Idle
        reset_dut;

        // 2. Clean packets
        $display("[1] Normal clean packets");
        run_packet(11'h2A5, 15'h0000, 15'h0000);
        run_packet(11'h000, 15'h0000, 15'h0000);
        run_packet(11'h7FF, 15'h0000, 15'h0000);

        // 3. 1-bit error in header (parity bit and data bit)
        $display("[2] 1-bit error in header");
        run_packet(11'h123, 15'h0001, 15'h0000);
        run_packet(11'h123, 15'h0400, 15'h0000);

        // 4. 1-bit error in payload (data bit and parity bit)
        $display("[3] 1-bit error in payload");
        run_packet(11'h55A, 15'h0000, 15'h0040);
        run_packet(11'h55A, 15'h0000, 15'h0002);

        // 5. 2-bit error in header and payload
        $display("[4] 2-bit errors in header and payload");
        run_packet(11'h3C9, 15'h0003, 15'h0000);
        run_packet(11'h3C9, 15'h4004, 15'h0000);
        run_packet(11'h4B1, 15'h0000, 15'h0210);
        run_packet(11'h4B1, 15'h0000, 15'h0005);

        // 6. Payload equals header (11'h7EB) without false trigger
        $display("[5] Payload equals header (7EB)");
        run_packet(11'h7EB, 15'h0000, 15'h0000);
        run_packet(11'h1D2, 15'h0000, 15'h0000);

        // 7. Back-to-back packets (11'h111 then 11'h7EB)
        $display("[6] Back-to-back packets");
        @(negedge clk);
        tx_start  = 1'b1;
        tx_data_i = 11'h111;
        @(negedge clk); // Packet 1 HDR
        tx_data_i = 11'h7EB;
        @(negedge clk); // Packet 1 PAYLOAD, RX sees HDR1
        check_rx(1'b1, 1'b0, 11'h000, 1'b0);
        @(negedge clk); // Packet 2 HDR, RX receives 11'h111
        check_rx(1'b1, 1'b0, 11'h111, 1'b1);
        tx_start  = 1'b0;
        tx_data_i = 11'h000;
        @(negedge clk); // Packet 2 PAYLOAD, RX sees HDR2
        check_rx(1'b1, 1'b0, 11'h000, 1'b0);
        @(negedge clk); // Idle, RX receives 11'h7EB
        check_rx(1'b1, 1'b0, 11'h7EB, 1'b1);
        @(negedge clk); // Stay idle
        check_rx(1'b0, 1'b0, 11'h7EB, 1'b1);
        packets = packets + 2;

        // 8. Automated MATLAB system vector comparison (system_vectors.hex)
        $display("[7] MATLAB system vector comparison (system_vectors.hex)");
        reset_dut;
        have_prev_rx  = 1'b0;
        prev_rx_valid = 1'b0;
        prev_rx_error = 1'b0;
        prev_rx_data  = 11'h000;

        if ($value$plusargs("VEC_FILE=%s", vec_path)) begin
            fd = $fopen(vec_path, "r");
        end else begin
            vec_path = "matlab/vectors/system_vectors.hex";
            fd = $fopen(vec_path, "r");
            if (fd == 0) begin
                vec_path = "../../matlab/vectors/system_vectors.hex";
                fd = $fopen(vec_path, "r");
            end
        end

        if (fd == 0) begin
            $display("ERROR: Could not open system_vectors.hex");
            errors = errors + 1;
        end else begin
            @(negedge clk);
            while (!$feof(fd)) begin
                n_read = $fscanf(fd, "%h %h %h %h %h %h %h %h %h\n",
                                 v_start, v_data, v_err_mask,
                                 v_exp_tx_busy, v_exp_tx_link, v_exp_rx_link,
                                 v_exp_rx_valid, v_exp_rx_error, v_exp_rx_data);
                if (n_read == 9) begin
                    matlab_cyc = matlab_cyc + 1;
                    tx_start   = v_start;
                    tx_data_i  = v_data;
                    @(negedge clk);

                    if (tx_busy !== v_exp_tx_busy || tx_link_out !== v_exp_tx_link) begin
                        errors = errors + 1;
                        $display("FAIL MATLAB_TX[%0d]: exp busy=%b link=%h, got busy=%b link=%h",
                                 matlab_cyc, v_exp_tx_busy, v_exp_tx_link, tx_busy, tx_link_out);
                    end

                    if (have_prev_rx) begin
                        check_rx(prev_rx_valid, prev_rx_error, prev_rx_data, 1'b1);
                    end

                    err_mask = v_err_mask;
                    #0;
                    if (rx_link_in !== v_exp_rx_link) begin
                        errors = errors + 1;
                        $display("FAIL LINK[%0d]: exp %h, got %h", matlab_cyc, v_exp_rx_link, rx_link_in);
                    end

                    prev_rx_valid = v_exp_rx_valid;
                    prev_rx_error = v_exp_rx_error;
                    prev_rx_data  = v_exp_rx_data;
                    have_prev_rx  = 1'b1;
                end
            end
            $fclose(fd);

            if (have_prev_rx) begin
                tx_start  = 1'b0;
                tx_data_i = 11'h000;
                @(negedge clk);
                check_rx(prev_rx_valid, prev_rx_error, prev_rx_data, 1'b1);
            end
            err_mask = 15'h0000;
            $display("    Verified %0d MATLAB cycles", matlab_cyc);
        end

        $display("======================================");
        $display(" Packets Tested : %0d", packets);
        $display(" Errors         : %0d", errors);
        if (errors == 0)
            $display(" STATUS : TEST PASSED");
        else
            $display(" STATUS : TEST FAILED");
        $display("======================================");

        #10 $finish;
    end

endmodule
