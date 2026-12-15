//==============================================================================
// Testbench   : tx_tb
// Project     : PacketGuard-RTL2GDSII
// Description : Self-checking testbench for the TX module (tx.v).
//               Uses only top-level DUT ports so it remains compatible with
//               both RTL simulation and post-synthesis gate-level simulation.
//==============================================================================

`timescale 1ns/1ps

module tx_tb;

    //--------------------------------------------------------------------------
    // Parameters & Constants
    //--------------------------------------------------------------------------
    localparam time         CLK_PERIOD = 10ns; // 100 MHz
    localparam logic [14:0] IDLE_WORD  = 15'h0000;
    localparam logic [10:0] HDR_DATA   = 11'h7EB;
    localparam logic [3:0]  HDR_PARITY = 4'hE;
    localparam logic [14:0] HDR_WORD   = {HDR_DATA, HDR_PARITY}; // 15'h7EBE

    //--------------------------------------------------------------------------
    // DUT Signals
    //--------------------------------------------------------------------------
    logic        clk;
    logic        rst_n;
    logic        tx_start;
    logic [10:0] tx_data_i;
    logic        tx_busy;
    logic [14:0] tx_link_out;

    //--------------------------------------------------------------------------
    // Test Tracking Counters
    //--------------------------------------------------------------------------
    int unsigned total_checks;
    int unsigned total_errors;
    int unsigned packets_sent;

    //--------------------------------------------------------------------------
    // DUT Instantiation
    //--------------------------------------------------------------------------
    tx u_dut (
        .clk         (clk),
        .rst_n       (rst_n),
        .tx_start    (tx_start),
        .tx_data_i   (tx_data_i),
        .tx_busy     (tx_busy),
        .tx_link_out (tx_link_out)
    );

    //--------------------------------------------------------------------------
    // Clock Generation
    //--------------------------------------------------------------------------
    initial begin
        clk = 1'b0;
        forever #(CLK_PERIOD / 2) clk = ~clk;
    end

    //--------------------------------------------------------------------------
    // Golden Reference Functions (Spec Section 2a)
    //--------------------------------------------------------------------------
    function automatic logic [3:0] calc_hamming_parity(input logic [10:0] d);
        logic [3:0] p;
        p[3] = d[0] ^ d[1] ^ d[2] ^ d[4] ^ d[6] ^ d[7] ^ d[10];
        p[2] = d[2] ^ d[3] ^ d[4] ^ d[5] ^ d[7] ^ d[9] ^ d[10];
        p[1] = d[1] ^ d[2] ^ d[3] ^ d[4] ^ d[6] ^ d[8] ^ d[9];
        p[0] = d[0] ^ d[1] ^ d[2] ^ d[3] ^ d[5] ^ d[7] ^ d[8];
        return p;
    endfunction

    function automatic logic [14:0] encode_word(input logic [10:0] d);
        return {d, calc_hamming_parity(d)};
    endfunction

    function automatic logic [3:0] calc_syndrome(input logic [14:0] codeword);
        return calc_hamming_parity(codeword[14:4]) ^ codeword[3:0];
    endfunction

    //--------------------------------------------------------------------------
    // Verification Helper Tasks
    //--------------------------------------------------------------------------
    task automatic check_outputs(
        input string       ctx,
        input logic        exp_busy,
        input logic [14:0] exp_link
    );
        logic [3:0] syn;
        total_checks++;
        if (tx_busy !== exp_busy || tx_link_out !== exp_link) begin
            total_errors++;
            $error("[%0t] FAIL (%s): exp busy=%b link=15'h%04h, got busy=%b link=15'h%04h",
                   $time, ctx, exp_busy, exp_link, tx_busy, tx_link_out);
        end
        // Every word driven on the link (including IDLE=15'h0000) must have zero syndrome
        syn = calc_syndrome(tx_link_out);
        total_checks++;
        if (syn !== 4'b0000) begin
            total_errors++;
            $error("[%0t] FAIL (%s): Non-zero Hamming syndrome 4'b%04b for link=15'h%04h",
                   $time, ctx, syn, tx_link_out);
        end
    endtask

    task automatic apply_reset();
        rst_n     = 1'b0;
        tx_start  = 1'b0;
        tx_data_i = 11'h000;
        repeat (2) @(negedge clk);
        check_outputs("during reset", 1'b0, IDLE_WORD);
        rst_n = 1'b1;
        @(negedge clk);
        check_outputs("after reset release", 1'b0, IDLE_WORD);
    endtask

    // Send a single standalone packet (1-cycle tx_start pulse) and return to IDLE
    task automatic send_single_packet(
        input logic [10:0] payload,
        input logic        corrupt_data_during_tx,
        input string       label
    );
        logic [14:0] exp_payload_word;
        exp_payload_word = encode_word(payload);

        // Ensure we launch cleanly before posedge
        @(negedge clk);
        tx_start  = 1'b1;
        tx_data_i = payload;

        // Cycle 1: Header
        @(negedge clk);
        check_outputs({label, " - HDR"}, 1'b1, HDR_WORD);
        tx_start = 1'b0;
        if (corrupt_data_during_tx) begin
            tx_data_i = ~payload; // Verify TX latched payload at start edge
        end

        // Cycle 2: Payload
        @(negedge clk);
        check_outputs({label, " - PAYLOAD"}, 1'b1, exp_payload_word);
        tx_data_i = 11'h000;

        // Cycle 3: Back to IDLE
        @(negedge clk);
        check_outputs({label, " - IDLE"}, 1'b0, IDLE_WORD);
        packets_sent++;
    endtask

    // Send an array of back-to-back packets with zero idle bubbles
    task automatic send_burst(
        input logic [10:0] payloads[],
        input string       label
    );
        int idx;
        logic [14:0] exp_payload_word;

        if (payloads.size() == 0) return;

        @(negedge clk);
        tx_start  = 1'b1;
        tx_data_i = payloads[0];

        for (idx = 0; idx < payloads.size(); idx++) begin
            exp_payload_word = encode_word(payloads[idx]);

            // Cycle 1 of packet idx: HDR
            @(negedge clk);
            check_outputs($sformatf("%s[%0d] - HDR", label, idx), 1'b1, HDR_WORD);

            // Prepare next packet (or deassert tx_start on final packet)
            if (idx + 1 < payloads.size()) begin
                tx_start  = 1'b1;
                tx_data_i = payloads[idx + 1];
            end else begin
                tx_start  = 1'b0;
                tx_data_i = 11'h000;
            end

            // Cycle 2 of packet idx: PAYLOAD
            @(negedge clk);
            check_outputs($sformatf("%s[%0d] - PAYLOAD", label, idx), 1'b1, exp_payload_word);
            packets_sent++;
        end

        // Cycle after burst finishes: IDLE
        @(negedge clk);
        check_outputs({label, " - post-burst IDLE"}, 1'b0, IDLE_WORD);
    endtask

    //--------------------------------------------------------------------------
    // Main Stimulus & Test Sequence
    //--------------------------------------------------------------------------
    initial begin
        logic [10:0] burst_vec[];
        logic [10:0] walk_bit;
        logic [10:0] sweep_burst[];

        $dumpfile("tx_tb.vcd");
        $dumpvars(0);

        total_checks = 0;
        total_errors = 0;
        packets_sent = 0;

        $display("=================================================================");
        $display(" PacketGuard TX Testbench Started");
        $display("=================================================================");

        // Sanity check known header encoding before starting
        if (encode_word(HDR_DATA) !== 15'h7EBE) begin
            $fatal(1, "Golden encoder mismatch for HDR 11'h7EB: got 15'h%04h", encode_word(HDR_DATA));
        end

        // ----------------------------------------------------------------------
        // Test 1: Reset and Idle stability while tx_data_i toggles
        // ----------------------------------------------------------------------
        $display("[TEST 1] Reset and Idle stability...");
        apply_reset();
        for (int i = 0; i < 5; i++) begin
            @(negedge clk);
            tx_start  = 1'b0;
            tx_data_i = $urandom_range(0, 2047);
            @(negedge clk);
            check_outputs("idle with toggling data", 1'b0, IDLE_WORD);
        end
        tx_data_i = 11'h000;

        // ----------------------------------------------------------------------
        // Test 2: Single clean packet + data change mid-packet
        // ----------------------------------------------------------------------
        $display("[TEST 2] Single clean packet & input latch immunity...");
        send_single_packet(11'h2A5, 1'b1, "Test2_LatchCheck");
        send_single_packet(11'h55A, 1'b1, "Test2_AltPattern");

        // ----------------------------------------------------------------------
        // Test 3: tx_start held high during TX_HEADER (2-cycle pulse)
        // ----------------------------------------------------------------------
        $display("[TEST 3] tx_start held high during TX_HEADER (single frame only)...");
        @(negedge clk);
        tx_start  = 1'b1;
        tx_data_i = 11'h3C9;

        @(negedge clk); // Cycle 1: HDR (keep tx_start=1 and change tx_data_i)
        check_outputs("Test3 - HDR", 1'b1, HDR_WORD);
        tx_start  = 1'b1;
        tx_data_i = 11'h111; // Must NOT re-sample during HDR!

        @(negedge clk); // Cycle 2: PAYLOAD (now drop tx_start=0 before end of PAYLOAD)
        check_outputs("Test3 - PAYLOAD", 1'b1, encode_word(11'h3C9));
        tx_start  = 1'b0;

        @(negedge clk); // Cycle 3: Must return to IDLE, not send 11'h111
        check_outputs("Test3 - IDLE", 1'b0, IDLE_WORD);
        packets_sent++;

        // ----------------------------------------------------------------------
        // Test 4: Payload data equals header (11'h7EB)
        // ----------------------------------------------------------------------
        $display("[TEST 4] Payload equals header (11'h7EB)...");
        send_single_packet(11'h7EB, 1'b0, "Test4_PayloadEqHdr");

        // ----------------------------------------------------------------------
        // Test 5: Boundary & Walking-One patterns
        // ----------------------------------------------------------------------
        $display("[TEST 5] Boundary (000, 7FF) & Walking-One (11 bits)...");
        send_single_packet(11'h000, 1'b0, "Test5_AllZero");
        send_single_packet(11'h7FF, 1'b0, "Test5_AllOne");
        for (int b = 0; b < 11; b++) begin
            walk_bit = 11'h001 << b;
            send_single_packet(walk_bit, 1'b1, $sformatf("Test5_WalkBit%0d", b));
        end

        // ----------------------------------------------------------------------
        // Test 6: Back-to-back continuous transmission (zero idle bubbles)
        // ----------------------------------------------------------------------
        $display("[TEST 6] Back-to-back packet burst...");
        burst_vec = '{11'h123, 11'h7EB, 11'h456, 11'h000, 11'h7FF};
        send_burst(burst_vec, "Test6_Burst");

        // ----------------------------------------------------------------------
        // Test 7: Asynchronous reset mid-transmission (in HDR and in PAYLOAD)
        // ----------------------------------------------------------------------
        $display("[TEST 7] Asynchronous reset mid-transmission & recovery...");
        // 7a: Reset during TX_HEADER
        @(negedge clk);
        tx_start  = 1'b1;
        tx_data_i = 11'h6B2;
        @(negedge clk);
        check_outputs("Test7a - HDR before reset", 1'b1, HDR_WORD);
        tx_start = 1'b0;
        rst_n    = 1'b0;
        #1ns;
        check_outputs("Test7a - async reset in HDR", 1'b0, IDLE_WORD);
        @(negedge clk);
        rst_n = 1'b1;
        @(negedge clk);
        check_outputs("Test7a - recovered IDLE", 1'b0, IDLE_WORD);
        send_single_packet(11'h24D, 1'b0, "Test7a_PostResetPkt");

        // 7b: Reset during TX_PAYLOAD
        @(negedge clk);
        tx_start  = 1'b1;
        tx_data_i = 11'h37A;
        @(negedge clk);
        check_outputs("Test7b - HDR", 1'b1, HDR_WORD);
        tx_start = 1'b0;
        @(negedge clk);
        check_outputs("Test7b - PAYLOAD before reset", 1'b1, encode_word(11'h37A));
        rst_n = 1'b0;
        #1ns;
        check_outputs("Test7b - async reset in PAYLOAD", 1'b0, IDLE_WORD);
        @(negedge clk);
        rst_n = 1'b1;
        @(negedge clk);
        check_outputs("Test7b - recovered IDLE", 1'b0, IDLE_WORD);
        send_single_packet(11'h5E1, 1'b0, "Test7b_PostResetPkt");

        // ----------------------------------------------------------------------
        // Test 8: Exhaustive sweep of all 2048 11-bit payloads (burst + spaced)
        // ----------------------------------------------------------------------
        $display("[TEST 8] Exhaustive 2048-codeword sweep (11'h000..11'h7FF)...");
        sweep_burst = new[1024];
        for (int i = 0; i < 1024; i++) begin
            sweep_burst[i] = 11'(i);
        end
        send_burst(sweep_burst, "Test8_BurstLow");

        for (int i = 1024; i < 2048; i++) begin
            send_single_packet(11'(i), 1'b1, $sformatf("Test8_Spaced_%04d", i));
        end

        // ----------------------------------------------------------------------
        // Test 9: Automated MATLAB golden vector comparison (tx_vectors.hex)
        // ----------------------------------------------------------------------
        $display("[TEST 9] Automated MATLAB golden vector comparison (tx_vectors.hex)...");
        begin
            string       vec_path;
            int          fd;
            int          n_read;
            int unsigned matlab_cyc;
            logic        v_start;
            logic [10:0] v_data;
            logic        v_exp_busy;
            logic [14:0] v_exp_link;

            apply_reset();
            matlab_cyc = 0;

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
                $fatal(1, "Could not open MATLAB TX vector file (tried matlab/vectors/tx_vectors.hex and ../../matlab/vectors/tx_vectors.hex).");
            end

            @(negedge clk);
            while (!$feof(fd)) begin
                n_read = $fscanf(fd, "%h %h %h %h\n", v_start, v_data, v_exp_busy, v_exp_link);
                if (n_read == 4) begin
                    matlab_cyc++;
                    tx_start  = v_start;
                    tx_data_i = v_data;
                    @(negedge clk);
                    check_outputs($sformatf("Test9_MATLAB[%0d]", matlab_cyc), v_exp_busy, v_exp_link);
                end
            end
            $fclose(fd);
            $display("  Verified %0d cycles from %s", matlab_cyc, vec_path);
        end

        // ----------------------------------------------------------------------
        // Summary
        // ----------------------------------------------------------------------
        $display("=================================================================");
        $display(" Packets Sent : %0d", packets_sent);
        $display(" Total Checks : %0d", total_checks);
        $display(" Total Errors : %0d", total_errors);
        if (total_errors == 0) begin
            $display(" STATUS       : TEST PASSED");
        end else begin
            $display(" STATUS       : TEST FAILED");
        end
        $display("=================================================================");

        if (total_errors != 0) begin
            $fatal(1, "TX testbench failed with %0d error(s).", total_errors);
        end
        $finish;
    end

endmodule
