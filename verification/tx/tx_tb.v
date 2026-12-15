`timescale 1ns/1ps

module tx_tb;

    reg         clk;
    reg         rst_n;
    reg         tx_start;
    reg  [10:0] tx_data_i;
    wire        tx_busy;
    wire [14:0] tx_link_out;

    localparam [14:0] IDLE_WORD = 15'h0000;
    localparam [14:0] HDR_WORD  = 15'h7EBE;

    integer i;
    integer errors;
    integer packets;
    integer fd;
    integer n_read;
    integer matlab_cyc;

    reg [8*128-1:0] vec_path;
    reg             v_start;
    reg [10:0]      v_data;
    reg             v_exp_busy;
    reg [14:0]      v_exp_link;

    tx dut (
        .clk         (clk),
        .rst_n       (rst_n),
        .tx_start    (tx_start),
        .tx_data_i   (tx_data_i),
        .tx_busy     (tx_busy),
        .tx_link_out (tx_link_out)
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

    task check_tx;
        input        exp_busy;
        input [14:0] exp_link;
        begin
            if (tx_busy !== exp_busy || tx_link_out !== exp_link) begin
                errors = errors + 1;
                $display("FAIL @ %0t: exp busy=%b link=%h, got busy=%b link=%h",
                         $time, exp_busy, exp_link, tx_busy, tx_link_out);
            end
        end
    endtask

    task reset_dut;
        begin
            rst_n     = 1'b0;
            tx_start  = 1'b0;
            tx_data_i = 11'h000;
            repeat (2) @(negedge clk);
            check_tx(1'b0, IDLE_WORD);
            rst_n = 1'b1;
            @(negedge clk);
            check_tx(1'b0, IDLE_WORD);
        end
    endtask

    task send_packet;
        input [10:0] data;
        input        change_data;
        begin
            @(negedge clk);
            tx_start  = 1'b1;
            tx_data_i = data;

            // Cycle 1: Header
            @(negedge clk);
            check_tx(1'b1, HDR_WORD);
            tx_start = 1'b0;
            if (change_data)
                tx_data_i = ~data;

            // Cycle 2: Payload
            @(negedge clk);
            check_tx(1'b1, encode_word(data));
            tx_data_i = 11'h000;

            // Cycle 3: Back to Idle
            @(negedge clk);
            check_tx(1'b0, IDLE_WORD);
            packets = packets + 1;
        end
    endtask

    initial begin
        $dumpfile("tx_tb.vcd");
        $dumpvars(0);

        errors     = 0;
        packets    = 0;
        matlab_cyc = 0;

        $display("--- TX Testbench Started ---");

        // 1. Reset and Idle
        reset_dut;

        // 2. Clean packet + verify input is latched on tx_start
        $display("[1] Clean packet & input latch check");
        send_packet(11'h2A5, 1'b1);

        // 3. tx_start held high through header cycle (should send 1 packet only)
        $display("[2] Multi-cycle tx_start check");
        @(negedge clk);
        tx_start  = 1'b1;
        tx_data_i = 11'h3C9;
        @(negedge clk);
        check_tx(1'b1, HDR_WORD);
        tx_data_i = 11'h111; // keep tx_start=1 during header, must ignore 111
        @(negedge clk);
        check_tx(1'b1, encode_word(11'h3C9));
        tx_start  = 1'b0;
        tx_data_i = 11'h000;
        @(negedge clk);
        check_tx(1'b0, IDLE_WORD);
        packets = packets + 1;

        // 4. Payload equals header (11'h7EB)
        $display("[3] Payload equals header (7EB)");
        send_packet(11'h7EB, 1'b0);

        // 5. Boundary and walking-one patterns
        $display("[4] Boundary & walking-one patterns");
        send_packet(11'h000, 1'b0);
        send_packet(11'h7FF, 1'b0);
        for (i = 0; i < 11; i = i + 1) begin
            send_packet(11'h001 << i, 1'b1);
        end

        // 6. Back-to-back transmission (2 packets without idle gap)
        $display("[5] Back-to-back packets");
        @(negedge clk);
        tx_start  = 1'b1;
        tx_data_i = 11'h123;
        @(negedge clk);
        check_tx(1'b1, HDR_WORD);
        tx_data_i = 11'h456;
        @(negedge clk);
        check_tx(1'b1, encode_word(11'h123));
        @(negedge clk);
        check_tx(1'b1, HDR_WORD);
        tx_start  = 1'b0;
        tx_data_i = 11'h000;
        @(negedge clk);
        check_tx(1'b1, encode_word(11'h456));
        @(negedge clk);
        check_tx(1'b0, IDLE_WORD);
        packets = packets + 2;

        // 7. Async reset mid-packet & recovery
        $display("[6] Async reset mid-packet");
        @(negedge clk);
        tx_start  = 1'b1;
        tx_data_i = 11'h6B2;
        @(negedge clk);
        check_tx(1'b1, HDR_WORD);
        tx_start = 1'b0;
        rst_n    = 1'b0;
        #1;
        check_tx(1'b0, IDLE_WORD);
        @(negedge clk);
        rst_n = 1'b1;
        send_packet(11'h24D, 1'b0);

        // 8. Automated MATLAB vector comparison
        $display("[7] MATLAB vector comparison (tx_vectors.hex)");
        reset_dut;

        if ($value$plusargs("VEC_FILE=%s", vec_path)) begin
            fd = $fopen(vec_path, "r");
        end else begin
            vec_path = "matlab/vectors/tx_vectors.hex";
            fd = $fopen(vec_path, "r");
            if (fd == 0) begin
                vec_path = "../../matlab/vectors/tx_vectors.hex";
                fd = $fopen(vec_path, "r");
            end
        end

        if (fd == 0) begin
            $display("ERROR: Could not open tx_vectors.hex");
            errors = errors + 1;
        end else begin
            @(negedge clk);
            while (!$feof(fd)) begin
                n_read = $fscanf(fd, "%h %h %h %h\n", v_start, v_data, v_exp_busy, v_exp_link);
                if (n_read == 4) begin
                    matlab_cyc = matlab_cyc + 1;
                    tx_start   = v_start;
                    tx_data_i  = v_data;
                    @(negedge clk);
                    check_tx(v_exp_busy, v_exp_link);
                end
            end
            $fclose(fd);
            $display("    Verified %0d MATLAB cycles", matlab_cyc);
        end

        $display("======================================");
        $display(" Packets Sent : %0d", packets);
        $display(" Errors       : %0d", errors);
        if (errors == 0)
            $display(" STATUS : TEST PASSED");
        else
            $display(" STATUS : TEST FAILED");
        $display("======================================");

        #10 $finish;
    end

endmodule
