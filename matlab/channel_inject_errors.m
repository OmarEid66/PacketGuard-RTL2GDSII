function [rx_link_out, err_mask_vec] = channel_inject_errors(tx_link_in, cycle_indices, bit_positions)
%CHANNEL_INJECT_ERRORS Inject deterministic bit-flip errors onto the 15-bit link.
%
%   [rx_link_out, err_mask_vec] = channel_inject_errors(tx_link_in, cycle_indices, bit_positions)
%
%   Inputs:
%     tx_link_in    - Nx1 uint16 15-bit link stream from tx_model
%     cycle_indices - 1xM vector of 1-based cycle indices where errors occur
%     bit_positions - 1xM cell array (each cell holds 0-based bit indices in 0..14)
%                     OR 1xM numeric vector (single bit index per cycle)
%                     Bit mapping matches RTL Codeword[14:0] = {DATA[10:0], P[3:0]}:
%                       0..3  -> P(0)..P(3)
%                       4..14 -> D(0)..D(10)
%
%   Outputs:
%     rx_link_out   - Nx1 uint16 corrupted 15-bit link stream
%     err_mask_vec  - Nx1 uint16 XOR error mask applied per cycle

    tx_col = uint16(tx_link_in(:));
    n = numel(tx_col);
    err_mask_vec = zeros(n, 1, 'uint16');

    if nargin < 2 || isempty(cycle_indices)
        rx_link_out = tx_col;
        return;
    end

    if ~iscell(bit_positions)
        bit_positions = num2cell(bit_positions);
    end

    if numel(cycle_indices) ~= numel(bit_positions)
        error('channel_inject_errors:SizeMismatch', ...
              'cycle_indices and bit_positions must have the same number of entries.');
    end

    for i = 1:numel(cycle_indices)
        cyc = cycle_indices(i);
        if cyc < 1 || cyc > n
            error('channel_inject_errors:CycleOutOfRange', ...
                  'Cycle index %d out of range [1..%d].', cyc, n);
        end
        bits = bit_positions{i};
        mask = uint16(0);
        for b = bits(:)'
            if b < 0 || b > 14
                error('channel_inject_errors:BitOutOfRange', ...
                      'Bit position %d out of range [0..14].', b);
            end
            mask = bitor(mask, bitshift(uint16(1), b));
        end
        err_mask_vec(cyc) = bitxor(err_mask_vec(cyc), mask);
    end

    rx_link_out = bitxor(tx_col, err_mask_vec);
end
