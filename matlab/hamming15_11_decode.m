function [data_u16, syndrome_u8, word_err] = hamming15_11_decode(codeword_u16, use_builtin)
%HAMMING15_11_DECODE Systematic Hamming (15,11) error detection (syndrome check).
%
%   [data_u16, syndrome_u8, word_err] = hamming15_11_decode(codeword_u16, use_builtin)
%
%   Spec Codeword Format:
%     Codeword[14:0] = {DATA[10:0], P(3), P(2), P(1), P(0)}
%
%   Computes the 4-bit syndrome S[3:0] by recomputing parity from DATA[10:0]
%   and XORing with received PARITY[3:0] (equivalently mod(H * cw_reordered', 2)
%   using MATLAB's hammgen(4) parity-check matrix).
%   No error correction is performed per project specification.
%
%   Inputs:
%     codeword_u16 - Scalar or array of 15-bit received codewords (0..32767)
%     use_builtin  - Optional logical flag (default: true) using hammgen(4)
%
%   Outputs:
%     data_u16     - Extracted 11-bit DATA[10:0] field (uint16)
%     syndrome_u8  - 4-bit syndrome S[3:0] (uint8, 0..15)
%     word_err     - Logical error indicator (true when syndrome_u8 ~= 0)

    if nargin < 2
        use_builtin = true;
    end

    cw_vec = uint16(codeword_u16(:));
    if any(cw_vec > uint16(32767))
        error('hamming15_11_decode:RangeError', 'Codeword must fit in 15 bits (0..32767).');
    end

    n = numel(cw_vec);
    % Extract DATA[10:0] and received PARITY[3:0]
    data_vec   = bitshift(cw_vec, -4);
    rx_par_vec = uint8(bitand(cw_vec, uint16(15)));

    if use_builtin
        if isempty(which('hammgen'))
            error('hamming15_11_decode:NoToolbox', ...
                  'Communications Toolbox hammgen() not found; pass use_builtin=false.');
        end
        persistent H_cached;
        if isempty(H_cached)
            H_cached = hammgen(4);
        end
        % Convert RTL {DATA[10:0], P[3:0]} -> MATLAB [P[3:0], DATA[10:0]]
        cw_rtl_bits     = double(bitget(repmat(cw_vec, 1, 15), repmat(15:-1:1, n, 1)));
        cw_builtin_bits = [cw_rtl_bits(:, 12:15), cw_rtl_bits(:, 1:11)];
        syn_bits        = mod(cw_builtin_bits * H_cached', 2); % N x 4: [S3 S2 S1 S0]
        syn_weights     = uint8([8 4 2 1]);
        syndrome_vec    = uint8(sum(uint8(syn_bits) .* repmat(syn_weights, n, 1), 2));
    else
        [~, ~, exp_par_bits] = hamming15_11_encode(data_vec, false);
        exp_par_vec = uint8(sum(uint8(exp_par_bits) .* repmat(uint8([8 4 2 1]), n, 1), 2));
        syndrome_vec = bitxor(exp_par_vec, rx_par_vec);
    end

    err_vec = (syndrome_vec ~= uint8(0));

    data_u16    = reshape(data_vec, size(codeword_u16));
    syndrome_u8 = reshape(syndrome_vec, size(codeword_u16));
    word_err    = reshape(err_vec, size(codeword_u16));
end
