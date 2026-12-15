%==========================================================================
% Script      : run_packetguard_sim.m
% Project     : PacketGuard-RTL2GDSII
% Description : Golden reference verification for the Hamming (15,11)
%               packet transceiver (Part I & Part II RTL co-verification).
%               1) Verifies MATLAB built-in encode()/hammgen() bit ordering
%                  against the RTL specification XOR equations across all
%                  2048 codewords and all 1-bit / 2-bit error patterns.
%               2) Runs cycle-accurate TX -> Channel -> RX system scenarios
%                  (clean, 1-bit/2-bit HDR & PAYLOAD errors, payload==HDR,
%                  back-to-back burst recovery, and randomized stress).
%               3) Generates waveforms/summary plots in matlab/results/ and
%                  SystemVerilog-compatible hex vectors in matlab/vectors/.
%==========================================================================

clear; clc; close all;

script_dir  = fileparts(mfilename('fullpath'));
addpath(script_dir);

results_dir = fullfile(script_dir, 'results');
vectors_dir = fullfile(script_dir, 'vectors');
if ~exist(results_dir, 'dir'), mkdir(results_dir); end
if ~exist(vectors_dir, 'dir'), mkdir(vectors_dir); end

summary_path = fullfile(results_dir, 'matlab_sim_summary.txt');
fid_log = fopen(summary_path, 'w');
log_msg = @(varargin) log_both(fid_log, varargin{:});

log_msg('=================================================================\n');
log_msg(' PacketGuard-RTL2GDSII : MATLAB Golden Reference Simulation\n');
log_msg('=================================================================\n');

%--------------------------------------------------------------------------
% PHASE 1: Built-in encode() vs Spec Equations & Exhaustive Error Detection
%--------------------------------------------------------------------------
log_msg('[PHASE 1] Codec & Bit-Ordering Verification...\n');

hdr_data = uint16(hex2dec('7EB')); % 11'h7EB = 2027
hdr_bits_msb = double(bitget(hdr_data, 11:-1:1));
raw_builtin_hdr = encode(hdr_bits_msb, 15, 11, 'hamming');
[hdr_cw_builtin, ~, hdr_par_builtin] = hamming15_11_encode(hdr_data, true);
[hdr_cw_spec,    ~, ~]               = hamming15_11_encode(hdr_data, false);

log_msg('  Known HDR input     : 11''h%03X (%s)\n', hdr_data, num2str(hdr_bits_msb, '%d'));
log_msg('  MATLAB encode() raw : [%s | %s] (Parity first)\n', ...
        num2str(raw_builtin_hdr(1:4), '%d'), num2str(raw_builtin_hdr(5:15), '%d'));
log_msg('  RTL Spec reordered  : 15''h%04X  (P=4''h%X, {DATA[10:0], P[3:0]})\n', ...
        hdr_cw_builtin, sum(uint16(hdr_par_builtin) .* uint16([8 4 2 1])));

assert(hdr_cw_builtin == uint16(hex2dec('7EBE')), 'Header codeword mismatch!');
assert(hdr_cw_builtin == hdr_cw_spec, 'Built-in vs spec header mismatch!');

% Exhaustive check across all 2048 11-bit words
all_data = uint16(0:2047)';
cw_builtin_all = hamming15_11_encode(all_data, true);
cw_spec_all    = hamming15_11_encode(all_data, false);
codec_mismatches = sum(cw_builtin_all ~= cw_spec_all);
assert(codec_mismatches == 0, 'Exhaustive encode mismatch detected!');
log_msg('  All 2048 codewords  : Built-in encode() == Spec XOR (0 mismatches)\n');

% Clean codeword syndrome check (all 2048)
[dec_data_all, syn_clean_all, err_clean_all] = hamming15_11_decode(cw_builtin_all, true);
assert(all(dec_data_all == all_data) && all(syn_clean_all == 0) && ~any(err_clean_all));
clean_det_ok = sum(~err_clean_all);
log_msg('  Clean codewords     : %d / %d zero-syndrome pass\n', clean_det_ok, numel(all_data));

% Exhaustive 1-bit error detection across all 2048 * 15 = 30,720 patterns
err1_detected = 0;
err1_total    = numel(all_data) * 15;
for b = 0:14
    corrupted = bitxor(cw_builtin_all, bitshift(uint16(1), b));
    [~, ~, w_err] = hamming15_11_decode(corrupted, true);
    err1_detected = err1_detected + sum(w_err);
end
assert(err1_detected == err1_total, 'Missed a 1-bit error!');
log_msg('  1-bit error sweep   : %d / %d detected (100.00%%)\n', err1_detected, err1_total);

% Exhaustive 2-bit error detection across all 2048 * C(15,2) = 215,040 patterns
err2_detected = 0;
pair_count    = 0;
for b1 = 0:13
    for b2 = (b1+1):14
        pair_count = pair_count + 1;
        mask2 = bitor(bitshift(uint16(1), b1), bitshift(uint16(1), b2));
        corrupted = bitxor(cw_builtin_all, mask2);
        [~, ~, w_err] = hamming15_11_decode(corrupted, true);
        err2_detected = err2_detected + sum(w_err);
    end
end
err2_total = numel(all_data) * pair_count;
assert(err2_detected == err2_total, 'Missed a 2-bit error!');
log_msg('  2-bit error sweep   : %d / %d detected (100.00%% across %d bit-pairs)\n', ...
        err2_detected, err2_total, pair_count);

% Informative 3-bit aliasing demonstration (D(0)=bit4, P(3)=bit3, P(0)=bit0)
mask3_alias = bitor(bitor(bitshift(uint16(1), 4), bitshift(uint16(1), 3)), uint16(1));
[~, syn3, err3] = hamming15_11_decode(bitxor(hdr_cw_builtin, mask3_alias), true);
log_msg('  3-bit note (info)   : Mask {bit4,bit3,bit0} aliases syndrome=4''h%X (err=%d, d_min=3)\n', ...
        syn3, err3);

%--------------------------------------------------------------------------
% PHASE 2A: Directed System Scenarios (Cycles 1..36)
%--------------------------------------------------------------------------
log_msg('\n[PHASE 2A] Cycle-Accurate Directed System Scenarios...\n');

n_dir = 36;
dir_tx_start = false(n_dir, 1);
dir_tx_data  = zeros(n_dir, 1, 'uint16');

% Helper expected vectors for directed sequence
exp_rx_valid_dir = false(n_dir, 1);
exp_rx_error_dir = false(n_dir, 1);
exp_rx_data_dir  = zeros(n_dir, 1, 'uint16');

% Scenario A (Cyc 3-4): Clean packet 11'h2A5 (change data during HDR to test latch)
dir_tx_start(3) = true;  dir_tx_data(3) = uint16(hex2dec('2A5'));
dir_tx_data(4)  = uint16(hex2dec('555')); % ignored by TX during TX_HEADER
exp_rx_valid_dir(3)   = true; % Clean header accepted
exp_rx_valid_dir(4)   = true; % Clean payload accepted
exp_rx_data_dir(4:6)  = uint16(hex2dec('2A5'));

% Scenario B (Cyc 6-7): Payload equals header (11'h7EB) without false trigger
dir_tx_start(6) = true;  dir_tx_data(6) = uint16(hex2dec('7EB'));
exp_rx_valid_dir(6)   = true; % Clean header accepted
exp_rx_valid_dir(7)   = true; % Clean payload 11'h7EB accepted
exp_rx_data_dir(7:15) = uint16(hex2dec('7EB'));

% Scenario C1 (Cyc 9-10): 1-bit error in HDR parity (bit 1)
dir_tx_start(9)  = true; dir_tx_data(9)  = uint16(hex2dec('3C9'));
exp_rx_error_dir(9)   = true;

% Scenario C2 (Cyc 12-13): 1-bit error in HDR data (bit 10)
dir_tx_start(12) = true; dir_tx_data(12) = uint16(hex2dec('1F4'));
exp_rx_error_dir(12)  = true;

% Scenario D (Cyc 15-16): 1-bit error in PAYLOAD data (bit 8 -> 11'h55A ^ 0x10 = 11'h54A)
dir_tx_start(15) = true; dir_tx_data(15) = uint16(hex2dec('55A'));
exp_rx_valid_dir(15)  = true;
exp_rx_error_dir(16)  = true;
exp_rx_data_dir(16:21)= uint16(hex2dec('54A')); % RX_DATA captures corrupted link_data

% Scenario E1 (Cyc 18-19): 2-bit error in HDR (bits 14, 2)
dir_tx_start(18) = true; dir_tx_data(18) = uint16(hex2dec('4B1'));
exp_rx_error_dir(18)  = true;

% Scenario E2 (Cyc 21-22): 2-bit error in PAYLOAD (bits 5, 0 -> 11'h60D ^ 0x02 = 11'h60F)
dir_tx_start(21) = true; dir_tx_data(21) = uint16(hex2dec('60D'));
exp_rx_valid_dir(21)  = true;
exp_rx_error_dir(22)  = true;
exp_rx_data_dir(22:24)= uint16(hex2dec('60F'));

% Scenario F (Cyc 24-33): Back-to-back burst (5 consecutive frames)
%   24-25: 11'h111 clean
%   26-27: 11'h222 2-bit HDR error (bits 12, 7) -> cyc 27 ignored silently
%   28-29: 11'h7EB clean (proves instant re-sync!)
%   30-31: 11'h333 1-bit PAYLOAD error (bit 0)
%   32-33: 11'h444 clean
dir_tx_start(24) = true; dir_tx_data(24) = uint16(hex2dec('111'));
dir_tx_start(26) = true; dir_tx_data(26) = uint16(hex2dec('222'));
dir_tx_start(28) = true; dir_tx_data(28) = uint16(hex2dec('7EB'));
dir_tx_start(30) = true; dir_tx_data(30) = uint16(hex2dec('333'));
dir_tx_start(32) = true; dir_tx_data(32) = uint16(hex2dec('444'));

exp_rx_valid_dir(24)    = true;
exp_rx_valid_dir(25)    = true;
exp_rx_data_dir(25:28)  = uint16(hex2dec('111'));
exp_rx_error_dir(26)    = true;
exp_rx_valid_dir(28)    = true;
exp_rx_valid_dir(29)    = true;
exp_rx_data_dir(29:30)  = uint16(hex2dec('7EB'));
exp_rx_valid_dir(30)    = true;
exp_rx_error_dir(31)    = true;
exp_rx_data_dir(31:32)  = uint16(hex2dec('333')); % bit 0 flipped in parity only
exp_rx_valid_dir(32)    = true;
exp_rx_valid_dir(33)    = true;
exp_rx_data_dir(33:end) = uint16(hex2dec('444'));

% Run TX model
[dir_tx_link, dir_tx_busy, dir_tx_state] = tx_model(dir_tx_start, dir_tx_data, true);

% Inject channel errors matching Scenarios C..F
err_cycles = [9, 12, 16, 18, 22, 26, 31];
err_bits   = {1, 10, 8, [14 2], [5 0], [12 7], 0};
[dir_rx_link, dir_err_mask] = channel_inject_errors(dir_tx_link, err_cycles, err_bits);

% Run RX model
[dir_rx_data, dir_rx_valid, dir_rx_error, dir_rx_syn, dir_rx_state] = rx_model(dir_rx_link, true);

% Verify every cycle of directed test
assert(isequal(dir_rx_valid, exp_rx_valid_dir), 'Directed rx_valid mismatch!');
assert(isequal(dir_rx_error, exp_rx_error_dir), 'Directed rx_error mismatch!');
assert(isequal(dir_rx_data,  exp_rx_data_dir),  'Directed rx_data mismatch!');
assert(~any(dir_rx_valid & dir_rx_error),       'rx_valid and rx_error asserted simultaneously!');

log_msg('  Directed Scenarios A-F: 36 cycles verified (0 mismatches)\n');
log_msg('    - Clean frames RX ok   : 4 / 4 (incl. 11''h7EB payload & burst)\n');
log_msg('    - HDR errors detected  : 4 / 4 (2x 1-bit, 2x 2-bit)\n');
log_msg('    - PAYLOAD errors det.  : 3 / 3 (2x 1-bit, 1x 2-bit)\n');

%--------------------------------------------------------------------------
% PHASE 2B: Randomized Multi-Packet Stress Simulation (200 Packets)
%--------------------------------------------------------------------------
log_msg('\n[PHASE 2B] Randomized 200-Packet Stress Simulation...\n');
rng(42, 'twister');

n_pkts = 200;
% Categories:
%   1: Clean random
%   2: Clean payload == 11'h7EB
%   3: 1-bit HDR error
%   4: 1-bit PAYLOAD error
%   5: 2-bit HDR error
%   6: 2-bit PAYLOAD error
pkt_types = zeros(n_pkts, 1);
pkt_data  = uint16(randi([0 2047], n_pkts, 1));

% Build stimulus stream with mix of back-to-back and idle gaps
rand_tx_start = false(0, 1);
rand_tx_data  = zeros(0, 1, 'uint16');
rand_err_cyc  = [];
rand_err_bits = {};
exp_v_rand = false(0, 1);
exp_e_rand = false(0, 1);
exp_d_rand = zeros(0, 1, 'uint16');
cur_held_data = uint16(0);

cat_counts   = zeros(6, 1);
cat_detected = zeros(6, 1);

for p = 1:n_pkts
    cat = randi([1 6]);
    if cat == 2
        pkt_data(p) = hdr_data;
    elseif (cat == 3 || cat == 5) && (pkt_data(p) == hdr_data)
        % Avoid rare coincidence of HDR error followed by uncorrupted 11'h7EB payload
        pkt_data(p) = uint16(0);
    end
    pkt_types(p) = cat;
    cat_counts(cat) = cat_counts(cat) + 1;

    % Optional idle gap (0 to 2 cycles) before packet
    gap = randi([0 2]);
    for g = 1:gap
        rand_tx_start(end+1, 1) = false;
        rand_tx_data(end+1, 1)  = uint16(randi([0 2047]));
        exp_v_rand(end+1, 1) = false;
        exp_e_rand(end+1, 1) = false;
        exp_d_rand(end+1, 1) = cur_held_data;
    end

    % Packet HDR cycle
    hdr_cyc = numel(rand_tx_start) + 1;
    rand_tx_start(end+1, 1) = true;
    rand_tx_data(end+1, 1)  = pkt_data(p);

    % Packet PAYLOAD cycle
    pay_cyc = hdr_cyc + 1;
    rand_tx_start(end+1, 1) = false;
    rand_tx_data(end+1, 1)  = uint16(0);

    switch cat
        case {1, 2} % Clean
            exp_v_rand(hdr_cyc, 1) = true;  exp_e_rand(hdr_cyc, 1) = false; exp_d_rand(hdr_cyc, 1) = cur_held_data;
            cur_held_data = pkt_data(p);
            exp_v_rand(pay_cyc, 1) = true;  exp_e_rand(pay_cyc, 1) = false; exp_d_rand(pay_cyc, 1) = cur_held_data;

        case 3 % 1-bit HDR
            b = randperm(15, 1) - 1;
            rand_err_cyc(end+1)  = hdr_cyc;
            rand_err_bits{end+1} = b;
            exp_v_rand(hdr_cyc, 1) = false; exp_e_rand(hdr_cyc, 1) = true;  exp_d_rand(hdr_cyc, 1) = cur_held_data;
            exp_v_rand(pay_cyc, 1) = false; exp_e_rand(pay_cyc, 1) = false; exp_d_rand(pay_cyc, 1) = cur_held_data;

        case 4 % 1-bit PAYLOAD
            b = randperm(15, 1) - 1;
            rand_err_cyc(end+1)  = pay_cyc;
            rand_err_bits{end+1} = b;
            exp_v_rand(hdr_cyc, 1) = true;  exp_e_rand(hdr_cyc, 1) = false; exp_d_rand(hdr_cyc, 1) = cur_held_data;
            % RX_DATA captures corrupted link_data slice DATA[10:0]
            data_flip = bitshift(bitshift(uint16(1), b), -4);
            cur_held_data = bitxor(pkt_data(p), data_flip);
            exp_v_rand(pay_cyc, 1) = false; exp_e_rand(pay_cyc, 1) = true;  exp_d_rand(pay_cyc, 1) = cur_held_data;

        case 5 % 2-bit HDR
            b = randperm(15, 2) - 1;
            rand_err_cyc(end+1)  = hdr_cyc;
            rand_err_bits{end+1} = b;
            exp_v_rand(hdr_cyc, 1) = false; exp_e_rand(hdr_cyc, 1) = true;  exp_d_rand(hdr_cyc, 1) = cur_held_data;
            exp_v_rand(pay_cyc, 1) = false; exp_e_rand(pay_cyc, 1) = false; exp_d_rand(pay_cyc, 1) = cur_held_data;

        case 6 % 2-bit PAYLOAD
            b = randperm(15, 2) - 1;
            rand_err_cyc(end+1)  = pay_cyc;
            rand_err_bits{end+1} = b;
            exp_v_rand(hdr_cyc, 1) = true;  exp_e_rand(hdr_cyc, 1) = false; exp_d_rand(hdr_cyc, 1) = cur_held_data;
            mask2 = bitor(bitshift(uint16(1), b(1)), bitshift(uint16(1), b(2)));
            cur_held_data = bitxor(pkt_data(p), bitshift(mask2, -4));
            exp_v_rand(pay_cyc, 1) = false; exp_e_rand(pay_cyc, 1) = true;  exp_d_rand(pay_cyc, 1) = cur_held_data;
    end
end

% Trailing idle cycles
for g = 1:2
    rand_tx_start(end+1, 1) = false;
    rand_tx_data(end+1, 1)  = uint16(0);
    exp_v_rand(end+1, 1) = false;
    exp_e_rand(end+1, 1) = false;
    exp_d_rand(end+1, 1) = cur_held_data;
end

[rand_tx_link, rand_tx_busy, ~] = tx_model(rand_tx_start, rand_tx_data, true);
[rand_rx_link, rand_err_mask]   = channel_inject_errors(rand_tx_link, rand_err_cyc, rand_err_bits);
[rand_rx_data, rand_rx_valid, rand_rx_error, ~, ~] = rx_model(rand_rx_link, true);

assert(isequal(rand_rx_valid, exp_v_rand), 'Randomized rx_valid mismatch!');
assert(isequal(rand_rx_error, exp_e_rand), 'Randomized rx_error mismatch!');
assert(isequal(rand_rx_data,  exp_d_rand), 'Randomized rx_data mismatch!');
assert(~any(rand_rx_valid & rand_rx_error), 'Randomized valid & error overlap!');

% Summarize per-category results (clean header + clean payload each pulse rx_valid)
valid_cycles_exp = 2 * (cat_counts(1) + cat_counts(2)) + cat_counts(4) + cat_counts(6);
err_pkts_exp     = sum(cat_counts(3:6));
assert(sum(rand_rx_valid) == valid_cycles_exp, 'Valid cycle count mismatch!');
assert(sum(rand_rx_error) == err_pkts_exp,     'Error packet count mismatch!');

log_msg('  Total cycles simulated : %d (%d packets)\n', numel(rand_tx_start), n_pkts);
log_msg('  Clean random packets   : %d / %d valid\n', cat_counts(1), cat_counts(1));
log_msg('  Clean 11''h7EB payloads : %d / %d valid (0 false triggers)\n', cat_counts(2), cat_counts(2));
log_msg('  1-bit HDR errors       : %d / %d detected\n', cat_counts(3), cat_counts(3));
log_msg('  1-bit PAYLOAD errors   : %d / %d detected\n', cat_counts(4), cat_counts(4));
log_msg('  2-bit HDR errors       : %d / %d detected\n', cat_counts(5), cat_counts(5));
log_msg('  2-bit PAYLOAD errors   : %d / %d detected\n', cat_counts(6), cat_counts(6));
log_msg('  Cycle-by-cycle check   : 0 mismatches\n');

%--------------------------------------------------------------------------
% PHASE 3A: Export Golden Hex Vectors for SystemVerilog Co-Verification
%--------------------------------------------------------------------------
log_msg('\n[PHASE 3] Exporting Hex Vectors & Generating Report Plots...\n');

% Combine directed + randomized stream (insert 2 idle reset-like gap cycles?
% Note: directed stream ends with rx_data=11'h444, while rand starts holding 0.
% Export directed stream + clean separate or aligned system vectors:
% Keep directed stream clean as primary system/tx/rx vector + append randomized
% after resetting expected rx_data tracking? Actually TX starts in IDLE and
% RX starts in IDLE, only rx_data holds 11'h444 unless reset! So update
% exp_d_rand cleanly by running a combined stream through tx_model + rx_model.)
all_tx_start = [dir_tx_start; false(2, 1); rand_tx_start];
all_tx_data  = [dir_tx_data;  zeros(2, 1, 'uint16'); rand_tx_data];
all_err_mask = [dir_err_mask; zeros(2, 1, 'uint16'); rand_err_mask];

[all_tx_link, all_tx_busy, ~] = tx_model(all_tx_start, all_tx_data, true);
all_rx_link = bitxor(all_tx_link, all_err_mask);
[all_rx_data, all_rx_valid, all_rx_error, ~, ~] = rx_model(all_rx_link, true);

% Write TX vectors: <tx_start_hex> <tx_data_hex> <exp_tx_busy_hex> <exp_tx_link_out_hex>
write_hex_vectors(fullfile(vectors_dir, 'tx_vectors.hex'), ...
    '%01X %03X %01X %04X\n', ...
    [uint32(all_tx_start), uint32(all_tx_data), uint32(all_tx_busy), uint32(all_tx_link)]);

% Write RX vectors: <rx_link_in_hex> <exp_rx_valid_hex> <exp_rx_error_hex> <exp_rx_data_hex>
write_hex_vectors(fullfile(vectors_dir, 'rx_vectors.hex'), ...
    '%04X %01X %01X %03X\n', ...
    [uint32(all_rx_link), uint32(all_rx_valid), uint32(all_rx_error), uint32(all_rx_data)]);

% Write Full System vectors:
% <tx_start> <tx_data> <err_mask> <exp_tx_busy> <exp_tx_link_out> <rx_link_in> <exp_rx_valid> <exp_rx_error> <exp_rx_data>
write_hex_vectors(fullfile(vectors_dir, 'system_vectors.hex'), ...
    '%01X %03X %04X %01X %04X %04X %01X %01X %03X\n', ...
    [uint32(all_tx_start), uint32(all_tx_data), uint32(all_err_mask), ...
     uint32(all_tx_busy), uint32(all_tx_link), uint32(all_rx_link), ...
     uint32(all_rx_valid), uint32(all_rx_error), uint32(all_rx_data)]);

fid_readme = fopen(fullfile(vectors_dir, 'README_vectors.txt'), 'w');
fprintf(fid_readme, 'PacketGuard-RTL2GDSII Golden Simulation Vectors (Total cycles: %d)\n', numel(all_tx_start));
fprintf(fid_readme, '==================================================================\n');
fprintf(fid_readme, 'tx_vectors.hex     : tx_start(1b) tx_data(11b) exp_tx_busy(1b) exp_tx_link_out(15b)\n');
fprintf(fid_readme, 'rx_vectors.hex     : rx_link_in(15b) exp_rx_valid(1b) exp_rx_error(1b) exp_rx_data(11b)\n');
fprintf(fid_readme, 'system_vectors.hex : tx_start tx_data err_mask exp_tx_busy exp_tx_link_out rx_link_in exp_rx_valid exp_rx_error exp_rx_data\n');
fclose(fid_readme);

log_msg('  Exported vectors (%d cycles) to matlab/vectors/\n', numel(all_tx_start));

%--------------------------------------------------------------------------
% PHASE 3B: Generate Report Figures
%--------------------------------------------------------------------------
% Figure 1: Directed Scenarios Waveform Plot
fig1 = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1200 800]);
cyc = (1:n_dir)';

subplot(6, 1, 1);
stairs(cyc, double(dir_tx_start), 'LineWidth', 1.6, 'Color', [0.1 0.45 0.8]);
ylim([-0.2 1.3]); xlim([1 n_dir+1]); grid on;
ylabel('tx\_start'); title('PacketGuard Golden System Simulation - Directed Scenarios (Cycles 1..36)', 'FontWeight', 'bold');
set(gca, 'YTick', [0 1]);

subplot(6, 1, 2);
stairs(cyc, double(dir_tx_busy), 'LineWidth', 1.6, 'Color', [0.2 0.6 0.3]);
ylim([-0.2 1.3]); xlim([1 n_dir+1]); grid on;
ylabel('tx\_busy');
set(gca, 'YTick', [0 1]);

subplot(6, 1, 3);
stairs(cyc, double(dir_err_mask > 0), 'LineWidth', 1.6, 'Color', [0.9 0.35 0.1]);
ylim([-0.2 1.3]); xlim([1 n_dir+1]); grid on;
ylabel('err\_inj');
set(gca, 'YTick', [0 1]);

subplot(6, 1, 4);
stairs(cyc, double(dir_rx_valid), 'LineWidth', 1.6, 'Color', [0.0 0.55 0.25]);
ylim([-0.2 1.3]); xlim([1 n_dir+1]); grid on;
ylabel('rx\_valid');
set(gca, 'YTick', [0 1]);

subplot(6, 1, 5);
stairs(cyc, double(dir_rx_error), 'LineWidth', 1.6, 'Color', [0.85 0.15 0.15]);
ylim([-0.2 1.3]); xlim([1 n_dir+1]); grid on;
ylabel('rx\_error');
set(gca, 'YTick', [0 1]);

subplot(6, 1, 6);
stairs(cyc, double(dir_rx_data), 'LineWidth', 1.6, 'Color', [0.35 0.2 0.65]);
ylim([-150 2500]); xlim([1 n_dir+1]); grid on;
ylabel('rx\_data'); xlabel('Clock Cycle');

% Annotate key events on rx_data panel
text(4.1, double(dir_rx_data(4))+220, '0x2A5', 'FontSize', 8);
text(7.1, double(dir_rx_data(7))+200, '0x7EB (Data=HDR)', 'FontSize', 8);
text(25.1, double(dir_rx_data(25))+220, '0x111', 'FontSize', 8);
text(29.1, double(dir_rx_data(29))+200, '0x7EB (Burst Re-sync)', 'FontSize', 8);
text(33.1, double(dir_rx_data(33))+220, '0x444', 'FontSize', 8);

print(fig1, fullfile(results_dir, 'waveform_scenarios.png'), '-dpng', '-r200');
close(fig1);

% Figure 2: Exhaustive & Stress Error Detection Summary
fig2 = figure('Visible', 'off', 'Color', 'w', 'Position', [100 100 1200 460]);

subplot(1, 2, 1);
rates = [100.0 * clean_det_ok / numel(all_data), ...
         100.0 * err1_detected / err1_total, ...
         100.0 * err2_detected / err2_total];
b1 = bar(rates, 0.5);
b1.FaceColor = 'flat';
b1.CData = [0.2 0.65 0.35; 0.15 0.45 0.8; 0.55 0.3 0.75];
ylim([0 118]); grid on;
set(gca, 'XTick', 1:3, 'XTickLabel', {'Clean (0-bit)', '1-bit Error', '2-bit Error'});
ylabel('Rate (%)');
title('Exhaustive Codebook Verification (All 2048 Words)', 'FontWeight', 'bold');
text(1, rates(1)+3, sprintf('%d/%d', clean_det_ok, numel(all_data)), 'HorizontalAlignment', 'center', 'FontSize', 8);
text(2, rates(2)+3, sprintf('%d/%d', err1_detected, err1_total), 'HorizontalAlignment', 'center', 'FontSize', 8);
text(3, rates(3)+3, sprintf('%d/%d', err2_detected, err2_total), 'HorizontalAlignment', 'center', 'FontSize', 8);

subplot(1, 2, 2);
b2 = bar(cat_counts, 0.55);
b2.FaceColor = 'flat';
b2.CData = [0.2 0.65 0.35; 0.1 0.7 0.55; 0.9 0.5 0.15; 0.85 0.35 0.15; 0.8 0.15 0.2; 0.6 0.1 0.25];
grid on;
ylim([0 max(cat_counts) * 1.2]);
set(gca, 'XTick', 1:6, 'XTickLabel', {'Clean', 'Data=HDR', '1b HDR', '1b Pay', '2b HDR', '2b Pay'});
xtickangle(20);
ylabel('Packets Verified (100% Match)');
title('Randomized System Stress (200 Packets)', 'FontWeight', 'bold');
for idx = 1:6
    text(idx, cat_counts(idx)+1.2, sprintf('%d/%d', cat_counts(idx), cat_counts(idx)), ...
         'HorizontalAlignment', 'center', 'FontSize', 8);
end

print(fig2, fullfile(results_dir, 'error_detection_summary.png'), '-dpng', '-r200');
close(fig2);

log_msg('  Saved plots to matlab/results/\n');
log_msg('=================================================================\n');
log_msg(' STATUS : ALL MATLAB GOLDEN REFERENCE CHECKS PASSED\n');
log_msg('=================================================================\n');

fclose(fid_log);

%--------------------------------------------------------------------------
% Local Helpers
%--------------------------------------------------------------------------
function log_both(fid, fmt, varargin)
    fprintf(fmt, varargin{:});
    if fid > 0
        fprintf(fid, fmt, varargin{:});
    end
end

function write_hex_vectors(filepath, fmt, mat)
    fid = fopen(filepath, 'w');
    if fid < 0
        error('write_hex_vectors:OpenFailed', 'Could not open %s for writing.', filepath);
    end
    for r = 1:size(mat, 1)
        fprintf(fid, fmt, mat(r, :));
    end
    fclose(fid);
end
