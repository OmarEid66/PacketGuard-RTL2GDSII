//==============================================================================
// Testbench   : top_tb
// Project     : PacketGuard-RTL2GDSII
// Description : Self-checking loopback testbench for transceiver_top.v.
//               Connects tx_link_out to rx_link_in through a controllable bit
//               error mask and verifies all required Part II scenarios:
//                 1. Reset and idle stability
//                 2. Normal clean packet transmission (with data latch check)
//                 3. 1-bit errors in header
//                 4. 1-bit errors in payload (all 15 bit positions)
//                 5. 2-bit errors in header and payload (all 105 payload pairs)
//                 6. Payload equal to header (11'h7EB) without false trigger
//                 7. Back-to-back continuous transmission
//                 8. Asynchronous reset mid-transmission and recovery
//==============================================================================

`timescale 1ns/1ps

module top_tb;

    //--------------------------------------------------------------------------
    // Parameters & Constants
    //--------------------------------------------------------------------------
    localparam time         CLK_PERIOD = 10ns; // 100 MHz
    localparam logic [14:0] IDLE_WORD  = 15'h0000;
    localparam logic [10:0] HDR_DATA   = 11'h7EB;
    localparam logic [14:0] HDR_WORD   = 15'h7EBE;

    //--------------------------------------------------------------------------
    // DUT & Channel Signals
    //--------------------------------------------------------------------------
    logic        clk;
    logic        rst_n;
    logic        tx_start;
    logic [10:0] tx_data_i;
    logic        tx_busy;
    logic [14:0] tx_link_out;
    logic [14:0] link_err_mask;
    logic [14:0] rx_link_in;
    logic [10:0] rx_data;
    logic        rx_valid;
    logic        rx_error;

    // Loopback channel with deterministic XOR error injection
    assign rx_link_in = tx_link_out ^ link_err_mask;

    //--------------------------------------------------------------------------
    // Counters
    //--------------------------------------------------------------------------
    int unsigned total_checks;
    int unsigned total_errors;
    int unsigned packets_tested;

    //--------------------------------------------------------------------------
    // DUT Instantiation
    //--------------------------------------------------------------------------
    transceiver_top u_dut (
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

    //--------------------------------------------------------------------------
    // Clock Generation
    //--------------------------------------------------------------------------
    initial begin
        clk = 1'b0;
        forever #(CLK_PERIOD / 2) clk = ~clk;
    end

    //--------------------------------------------------------------------------
    // Golden Parity Function (Spec Section 2a)
    //--------------------------------------------------------------------------
    function automatic logic [14:0] encode_word(input logic [10:0] d);
        logic [3:0] p;
        p[3] = d[0] ^ d[1] ^ d[2] ^ d[4] ^ d[6] ^ d[7] ^ d[10];
        p[2] = d[2] ^ d[3] ^ d[4] ^ d[5] ^ d[7] ^ d[9] ^ d[10];
        p[1] = d[1] ^ d[2] ^ d[3] ^ d[4] ^ d[6] ^ d[8] ^ d[9];
        p[0] = d[0] ^ d[1] ^ d[2] ^ d[3] ^ d[5] ^ d[7] ^ d[8];
        return {d, p};
    endfunction

    //--------------------------------------------------------------------------
    // Checking Helpers
    //--------------------------------------------------------------------------
    task automatic check_tx(
        input string       ctx,
        input logic        exp_busy,
        input logic [14:0] exp_link
    );
        total_checks++;
        if (tx_busy !== exp_busy || tx_link_out !== exp_link) begin
            total_errors++;
            $error("[%0t] TX FAIL (%s): exp busy=%b link=15'h%04h, got busy=%b link=15'h%04h",
                   $time, ctx, exp_busy, exp_link, tx_busy, tx_link_out);
        end
    endtask

    task automatic check_rx_flags(
        input string ctx,
        input logic  exp_valid,
        input logic  exp_error
    );
        total_checks++;
        if (rx_valid !== exp_valid || rx_error !== exp_error) begin
            total_errors++;
            $error("[%0t] RX FAIL (%s): exp valid=%b error=%b, got valid=%b error=%b (data=11'h%03h)",
                   $time, ctx, exp_valid, exp_error, rx_valid, rx_error, rx_data);
        end
    endtask

    task automatic check_rx_data(
        input string       ctx,
        input logic [10:0] exp_data
    );
        total_checks++;
        if (rx_data !== exp_data) begin
            total_errors++;
            $error("[%0t] RX DATA FAIL (%s): exp 11'h%03h, got 11'h%03h",
                   $time, ctx, exp_data, rx_data);
        end
    endtask

    task automatic apply_reset();
        rst_n         = 1'b0;
        tx_start      = 1'b0;
        tx_data_i     = 11'h000;
        link_err_mask = 15'h0000;
        repeat (2) @(negedge clk);
        check_tx("during reset", 1'b0, IDLE_WORD);
        check_rx_flags("during reset", 1'b0, 1'b0);
        check_rx_data("during reset", 11'h000);
        rst_n = 1'b1;
        @(negedge clk);
        check_tx("after reset", 1'b0, IDLE_WORD);
        check_rx_flags("after reset", 1'b0, 1'b0);
    endtask

    // Drive a single framed packet with independent header & payload error masks
    task automatic run_packet(
        input logic [10:0] payload,
        input logic [14:0] hdr_err_mask,
        input logic [14:0] pay_err_mask,
        input logic        corrupt_tx_input,
        input string       label
    );
        logic [14:0] exp_pay_word;
        exp_pay_word = encode_word(payload);

        // Launch packet before posedge
        @(negedge clk);
        tx_start      = 1'b1;
        tx_data_i     = payload;
        link_err_mask = 15'h0000;

        // TX Cycle 1: TX drives HDR; inject hdr_err_mask on link before RX samples
        @(negedge clk);
        check_tx({label, " - TX HDR"}, 1'b1, HDR_WORD);
        tx_start      = 1'b0;
        link_err_mask = hdr_err_mask;
        if (corrupt_tx_input) begin
            tx_data_i = ~payload;
        end

        // TX Cycle 2: TX drives PAYLOAD; RX now shows HDR check result
        //             Inject pay_err_mask on link before RX samples PAYLOAD
        @(negedge clk);
        check_tx({label, " - TX PAYLOAD"}, 1'b1, exp_pay_word);
        tx_data_i = 11'h000;
        if (hdr_err_mask == 15'h0000) begin
            check_rx_flags({label, " - RX HDR ok"}, 1'b1, 1'b0);
        end else begin
            check_rx_flags({label, " - RX HDR err"}, 1'b0, 1'b1);
        end
        link_err_mask = pay_err_mask;

        // TX Cycle 3: TX returns to IDLE; RX now shows PAYLOAD check result
        @(negedge clk);
        check_tx({label, " - TX IDLE"}, 1'b0, IDLE_WORD);
        link_err_mask = 15'h0000;
        if (hdr_err_mask == 15'h0000) begin
            if (pay_err_mask == 15'h0000) begin
                check_rx_flags({label, " - RX PAYLOAD ok"}, 1'b1, 1'b0);
                check_rx_data({label, " - RX DATA"}, payload);
            end else begin
                check_rx_flags({label, " - RX PAYLOAD err"}, 1'b0, 1'b1);
            end
        end else begin
            // When header failed, RX stayed in RX_IDLE (non-header payload ignored)
            check_rx_flags({label, " - RX post-bad-HDR"}, 1'b0, 1'b0);
        end

        // Extra IDLE cycle to verify no false re-triggering
        @(negedge clk);
        check_tx({label, " - post IDLE"}, 1'b0, IDLE_WORD);
        check_rx_flags({label, " - RX idle"}, 1'b0, 1'b0);
        packets_tested++;
    endtask

    // Back-to-back clean burst across N payloads with zero idle cycles
    task automatic run_clean_burst(
        input logic [10:0] payloads[],
        input string       label
    );
        int idx;
        logic [14:0] exp_pay_word;

        if (payloads.size() == 0) return;

        @(negedge clk);
        tx_start      = 1'b1;
        tx_data_i     = payloads[0];
        link_err_mask = 15'h0000;

        for (idx = 0; idx < payloads.size(); idx++) begin
            exp_pay_word = encode_word(payloads[idx]);

            // TX drives HDR for packet idx
            @(negedge clk);
            check_tx($sformatf("%s[%0d] - TX HDR", label, idx), 1'b1, HDR_WORD);
            // If previous packet just finished PAYLOAD, check its RX result now
            if (idx > 0) begin
                check_rx_flags($sformatf("%s[%0d] - RX PAYLOAD ok", label, idx-1), 1'b1, 1'b0);
                check_rx_data($sformatf("%s[%0d] - RX DATA", label, idx-1), payloads[idx-1]);
            end

            if (idx + 1 < payloads.size()) begin
                tx_start  = 1'b1;
                tx_data_i = payloads[idx + 1];
            end else begin
                tx_start  = 1'b0;
                tx_data_i = 11'h000;
            end

            // TX drives PAYLOAD for packet idx; RX reports HDR ok for packet idx
            @(negedge clk);
            check_tx($sformatf("%s[%0d] - TX PAYLOAD", label, idx), 1'b1, exp_pay_word);
            check_rx_flags($sformatf("%s[%0d] - RX HDR ok", label, idx), 1'b1, 1'b0);
            packets_tested++;
        end

        // Final packet PAYLOAD result on RX + TX returns to IDLE
        @(negedge clk);
        check_tx({label, " - final TX IDLE"}, 1'b0, IDLE_WORD);
        check_rx_flags({label, " - final RX PAYLOAD ok"}, 1'b1, 1'b0);
        check_rx_data({label, " - final RX DATA"}, payloads[payloads.size()-1]);

        @(negedge clk);
        check_rx_flags({label, " - post-burst RX idle"}, 1'b0, 1'b0);
    endtask

    //--------------------------------------------------------------------------
    // Main Verification Sequence
    //--------------------------------------------------------------------------
    initial begin
        logic [10:0] burst_vec[];
        logic [14:0] mask2;

        $dumpfile("top_tb.vcd");
        $dumpvars(0);

        total_checks   = 0;
        total_errors   = 0;
        packets_tested = 0;

        $display("=================================================================");
        $display(" PacketGuard Transceiver Top-Level Testbench Started");
        $display("=================================================================");

        // ----------------------------------------------------------------------
        // Test 1: Reset and Idle stability
        // ----------------------------------------------------------------------
        $display("[TEST 1] Reset and idle stability...");
        apply_reset();
        for (int i = 0; i < 4; i++) begin
            @(negedge clk);
            tx_data_i = $urandom_range(0, 2047);
            @(negedge clk);
            check_tx("idle", 1'b0, IDLE_WORD);
            check_rx_flags("idle", 1'b0, 1'b0);
        end
        tx_data_i = 11'h000;

        // ----------------------------------------------------------------------
        // Test 2: Normal clean packet transmissions
        // ----------------------------------------------------------------------
        $display("[TEST 2] Normal clean packets (incl. input-latch & boundaries)...");
        run_packet(11'h2A5, 15'h0000, 15'h0000, 1'b1, "Test2_2A5");
        run_packet(11'h000, 15'h0000, 15'h0000, 1'b0, "Test2_000");
        run_packet(11'h7FF, 15'h0000, 15'h0000, 1'b1, "Test2_7FF");

        // ----------------------------------------------------------------------
        // Test 3: 1-bit error in header (all 15 codeword bit positions)
        // ----------------------------------------------------------------------
        $display("[TEST 3] 1-bit errors in header (all 15 bits)...");
        for (int b = 0; b < 15; b++) begin
            run_packet(11'h123, (15'h0001 << b), 15'h0000, 1'b0,
                       $sformatf("Test3_Hdr1b_bit%0d", b));
        end

        // ----------------------------------------------------------------------
        // Test 4: 1-bit error in payload (all 15 codeword bit positions)
        // ----------------------------------------------------------------------
        $display("[TEST 4] 1-bit errors in payload (all 15 bits)...");
        for (int b = 0; b < 15; b++) begin
            run_packet(11'h55A, 15'h0000, (15'h0001 << b), 1'b0,
                       $sformatf("Test4_Pay1b_bit%0d", b));
        end

        // ----------------------------------------------------------------------
        // Test 5: 2-bit errors in header and payload (all 105 pairs each)
        // ----------------------------------------------------------------------
        $display("[TEST 5] 2-bit errors in header and payload (all 105 pairs each)...");
        for (int b1 = 0; b1 < 14; b1++) begin
            for (int b2 = b1 + 1; b2 < 15; b2++) begin
                mask2 = (15'h0001 << b1) | (15'h0001 << b2);
                run_packet(11'h3C9, mask2, 15'h0000, 1'b0,
                           $sformatf("Test5_Hdr2b_%0d_%0d", b1, b2));
            end
        end

        for (int b1 = 0; b1 < 14; b1++) begin
            for (int b2 = b1 + 1; b2 < 15; b2++) begin
                mask2 = (15'h0001 << b1) | (15'h0001 << b2);
                run_packet(11'h4B1, 15'h0000, mask2, 1'b0,
                           $sformatf("Test5_Pay2b_%0d_%0d", b1, b2));
            end
        end

        // ----------------------------------------------------------------------
        // Test 6: Payload data equals header (11'h7EB) without false triggering
        // ----------------------------------------------------------------------
        $display("[TEST 6] Payload equals header (11'h7EB) without false trigger...");
        run_packet(11'h7EB, 15'h0000, 15'h0000, 1'b0, "Test6_PayEqHdr");
        // Verify clean follow-up packet immediately after 11'h7EB payload
        run_packet(11'h1D2, 15'h0000, 15'h0000, 1'b0, "Test6_PostHdrPay");

        // ----------------------------------------------------------------------
        // Test 7: Back-to-back continuous packet burst
        // ----------------------------------------------------------------------
        $display("[TEST 7] Back-to-back packet burst (incl. 11'h7EB mid-burst)...");
        burst_vec = '{11'h111, 11'h7EB, 11'h222, 11'h000, 11'h7FF, 11'h60D};
        run_clean_burst(burst_vec, "Test7_Burst");

        // ----------------------------------------------------------------------
        // Test 8: Asynchronous reset mid-transmission and recovery
        // ----------------------------------------------------------------------
        $display("[TEST 8] Async reset mid-transmission & clean recovery...");
        @(negedge clk);
        tx_start  = 1'b1;
        tx_data_i = 11'h6B2;
        @(negedge clk);
        check_tx("Test8 - TX HDR before reset", 1'b1, HDR_WORD);
        tx_start = 1'b0;
        rst_n    = 1'b0;
        #1ns;
        check_tx("Test8 - TX async reset", 1'b0, IDLE_WORD);
        check_rx_flags("Test8 - RX async reset", 1'b0, 1'b0);
        check_rx_data("Test8 - RX data async reset", 11'h000);
        @(negedge clk);
        rst_n = 1'b1;
        run_packet(11'h3A7, 15'h0000, 15'h0000, 1'b0, "Test8_Recovery");

        // ----------------------------------------------------------------------
        // Test 9: Automated MATLAB golden system vector comparison
        // ----------------------------------------------------------------------
        $display("[TEST 9] Automated MATLAB system vector comparison (system_vectors.hex)...");
        begin
            string       vec_path;
            int          fd;
            int          n_read;
            int unsigned matlab_cyc;
            logic        v_start;
            logic [10:0] v_data;
            logic [14:0] v_err_mask;
            logic        v_exp_tx_busy;
            logic [14:0] v_exp_tx_link;
            logic [14:0] v_exp_rx_link;
            logic        v_exp_rx_valid;
            logic        v_exp_rx_error;
            logic [10:0] v_exp_rx_data;
            logic        have_prev_rx;
            logic        prev_rx_valid;
            logic        prev_rx_error;
            logic [10:0] prev_rx_data;

            apply_reset();
            matlab_cyc    = 0;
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
                $fatal(1, "Could not open MATLAB system vector file (tried matlab/vectors/system_vectors.hex and ../../matlab/vectors/system_vectors.hex).");
            end

            @(negedge clk);
            while (!$feof(fd)) begin
                n_read = $fscanf(fd, "%h %h %h %h %h %h %h %h %h\n",
                                 v_start, v_data, v_err_mask,
                                 v_exp_tx_busy, v_exp_tx_link, v_exp_rx_link,
                                 v_exp_rx_valid, v_exp_rx_error, v_exp_rx_data);
                if (n_read == 9) begin
                    matlab_cyc++;
                    tx_start  = v_start;
                    tx_data_i = v_data;

                    @(negedge clk);
                    check_tx($sformatf("Test9_MATLAB_TX[%0d]", matlab_cyc),
                             v_exp_tx_busy, v_exp_tx_link);

                    if (have_prev_rx) begin
                        check_rx_flags($sformatf("Test9_MATLAB_RX[%0d]", matlab_cyc - 1),
                                       prev_rx_valid, prev_rx_error);
                        check_rx_data($sformatf("Test9_MATLAB_RX[%0d]", matlab_cyc - 1),
                                      prev_rx_data);
                    end

                    // Apply channel error mask on link for RX to sample on next posedge
                    link_err_mask = v_err_mask;
                    #0;
                    total_checks++;
                    if (rx_link_in !== v_exp_rx_link) begin
                        total_errors++;
                        $error("[%0t] LINK FAIL (Test9_MATLAB[%0d]): exp 15'h%04h, got 15'h%04h",
                               $time, matlab_cyc, v_exp_rx_link, rx_link_in);
                    end

                    prev_rx_valid = v_exp_rx_valid;
                    prev_rx_error = v_exp_rx_error;
                    prev_rx_data  = v_exp_rx_data;
                    have_prev_rx  = 1'b1;
                end
            end
            $fclose(fd);

            // Check final pipelined RX result
            if (have_prev_rx) begin
                tx_start  = 1'b0;
                tx_data_i = 11'h000;
                @(negedge clk);
                check_rx_flags($sformatf("Test9_MATLAB_RX[%0d]", matlab_cyc),
                               prev_rx_valid, prev_rx_error);
                check_rx_data($sformatf("Test9_MATLAB_RX[%0d]", matlab_cyc),
                              prev_rx_data);
            end
            link_err_mask = 15'h0000;
            $display("  Verified %0d cycles from %s", matlab_cyc, vec_path);
        end

        // ----------------------------------------------------------------------
        // Summary
        // ----------------------------------------------------------------------
        $display("=================================================================");
        $display(" Packets Tested : %0d", packets_tested);
        $display(" Total Checks   : %0d", total_checks);
        $display(" Total Errors   : %0d", total_errors);
        if (total_errors == 0) begin
            $display(" STATUS         : TEST PASSED");
        end else begin
            $display(" STATUS         : TEST FAILED");
        end
        $display("=================================================================");

        if (total_errors != 0) begin
            $fatal(1, "Top-level testbench failed with %0d error(s).", total_errors);
        end
        $finish;
    end

endmodule
