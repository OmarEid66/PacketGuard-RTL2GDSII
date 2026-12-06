function [codeword_u16, codeword_bits, parity_bits] = hamming15_11_encode(data_u16, use_builtin)
%HAMMING15_11_ENCODE Systematic Hamming (15,11) encoder matching PacketGuard RTL.
%
%   [codeword_u16, codeword_bits, parity_bits] = hamming15_11_encode(data_u16, use_builtin)
%
%   Spec Codeword Format:
%     Codeword[14:0] = {DATA[10:0], P(3), P(2), P(1), P(0)}
%
%   Note on MATLAB Communications Toolbox encode(..., 15, 11, 'hamming'):
%     MATLAB's built-in encode() returns [P(3:0), DATA(10:0)] with parity in
%     positions 1..4 and data in positions 5..15 (MSB-first bit ordering).
%     This function reorders [c(5:15), c(1:4)] to match the RTL specification
%     and cross-checks against the exact spec XOR equations when requested.
%
%   Inputs:
%     data_u16    - Scalar or array of 11-bit unsigned integers (0..2047)
%     use_builtin - Optional logical flag (default: true). When true, uses
%                   MATLAB's built-in encode() function and reorders bits.
%
%   Outputs:
%     codeword_u16  - 15-bit encoded integers (uint16, 0..32767)
%     codeword_bits - N x 15 binary matrix, MSB-first [D(10)..D(0), P(3)..P(0)]
%     parity_bits   - N x 4  binary matrix [P(3), P(2), P(1), P(0)]

    if nargin < 2
        use_builtin = true;
    end

    data_vec = uint16(data_u16(:));
    if any(data_vec > uint16(2047))
        error('hamming15_11_encode:RangeError', 'Input data must fit in 11 bits (0..2047).');
    end

    n = numel(data_vec);
    % Convert to N x 11 MSB-first bit matrix: column 1 = D(10), column 11 = D(0)
    data_bits = double(bitget(repmat(data_vec, 1, 11), repmat(11:-1:1, n, 1)));

    if use_builtin
        if isempty(which('encode'))
            error('hamming15_11_encode:NoToolbox', ...
                  'Communications Toolbox encode() not found; pass use_builtin=false.');
        end
        % Built-in encode produces [P(3), P(2), P(1), P(0), D(10)..D(0)]
        cw_builtin  = encode(data_bits, 15, 11, 'hamming');
        parity_bits = cw_builtin(:, 1:4);
        codeword_bits = [cw_builtin(:, 5:15), cw_builtin(:, 1:4)];
    else
        % Direct spec XOR equations (Section 2a of ASIC_Project.pdf)
        % Indexing in data_bits: D(k) is at column (11 - k)
        d0  = data_bits(:, 11);
        d1  = data_bits(:, 10);
        d2  = data_bits(:, 9);
        d3  = data_bits(:, 8);
        d4  = data_bits(:, 7);
        d5  = data_bits(:, 6);
        d6  = data_bits(:, 5);
        d7  = data_bits(:, 4);
        d8  = data_bits(:, 3);
        d9  = data_bits(:, 2);
        d10 = data_bits(:, 1);

        p3 = xor(xor(xor(d0, d1), xor(d2, d4)), xor(xor(d6, d7), d10));
        p2 = xor(xor(xor(d2, d3), xor(d4, d5)), xor(xor(d7, d9), d10));
        p1 = xor(xor(xor(d1, d2), xor(d3, d4)), xor(xor(d6, d8), d9));
        p0 = xor(xor(xor(d0, d1), xor(d2, d3)), xor(xor(d5, d7), d8));

        parity_bits   = double([p3, p2, p1, p0]);
        codeword_bits = [data_bits, parity_bits];
    end

    weights = uint16(2 .^ (14:-1:0));
    codeword_u16 = uint16(sum(uint16(codeword_bits) .* repmat(weights, n, 1), 2));
    codeword_u16 = reshape(codeword_u16, size(data_u16));
end
