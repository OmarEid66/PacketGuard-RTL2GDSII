function [tx_link_out, tx_busy, tx_state_trace] = tx_model(tx_start_vec, tx_data_vec, use_builtin)
%TX_MODEL Cycle-accurate golden model of the PacketGuard TX module.
%
%   [tx_link_out, tx_busy, tx_state_trace] = tx_model(tx_start_vec, tx_data_vec, use_builtin)
%
%   Matches rtl/tx/tx.sv, tx_ctrl.sv, and tx_parity_gen.sv cycle-for-cycle:
%     - TX_IDLE (0): drives 15'h0000 and tx_busy=0. When tx_start=1, latches
%       tx_data_i and parity, transitions to TX_HEADER, and drives 15'h7EBE.
%     - TX_HEADER (1): unconditionally transitions to TX_PAYLOAD and drives
%       the latched {tx_data_reg, parity_reg} with tx_busy=1.
%     - TX_PAYLOAD (2): if tx_start=1, latches next payload and transitions
%       back-to-back to TX_HEADER (15'h7EBE, tx_busy=1); otherwise returns to
%       TX_IDLE (15'h0000, tx_busy=0).
%
%   Inputs:
%     tx_start_vec - 1xN or Nx1 logical/binary start trigger vector
%     tx_data_vec  - 1xN or Nx1 11-bit payload vector (0..2047)
%     use_builtin  - Optional logical flag (default: true)
%
%   Outputs:
%     tx_link_out    - Nx1 uint16 15-bit physical link output stream
%     tx_busy        - Nx1 logical busy flag
%     tx_state_trace - Nx1 uint8 FSM state after each clock edge (0,1,2)

    if nargin < 3
        use_builtin = true;
    end

    tx_start_col = logical(tx_start_vec(:));
    tx_data_col  = uint16(tx_data_vec(:));
    n = numel(tx_start_col);

    if numel(tx_data_col) ~= n
        error('tx_model:SizeMismatch', 'tx_start_vec and tx_data_vec must have equal length.');
    end

    TX_IDLE    = uint8(0);
    TX_HEADER  = uint8(1);
    TX_PAYLOAD = uint8(2);

    IDLE_WORD = uint16(0);
    HDR_DATA  = uint16(hex2dec('7EB'));
    HDR_WORD  = hamming15_11_encode(HDR_DATA, use_builtin);

    state            = TX_IDLE;
    payload_word_reg = uint16(0);

    tx_link_out    = zeros(n, 1, 'uint16');
    tx_busy        = false(n, 1);
    tx_state_trace = zeros(n, 1, 'uint8');

    for k = 1:n
        switch state
            case TX_IDLE
                if tx_start_col(k)
                    payload_word_reg = hamming15_11_encode(tx_data_col(k), use_builtin);
                    state            = TX_HEADER;
                    tx_link_out(k)   = HDR_WORD;
                    tx_busy(k)       = true;
                else
                    state            = TX_IDLE;
                    tx_link_out(k)   = IDLE_WORD;
                    tx_busy(k)       = false;
                end

            case TX_HEADER
                state          = TX_PAYLOAD;
                tx_link_out(k) = payload_word_reg;
                tx_busy(k)     = true;

            case TX_PAYLOAD
                if tx_start_col(k)
                    payload_word_reg = hamming15_11_encode(tx_data_col(k), use_builtin);
                    state            = TX_HEADER;
                    tx_link_out(k)   = HDR_WORD;
                    tx_busy(k)       = true;
                else
                    state            = TX_IDLE;
                    tx_link_out(k)   = IDLE_WORD;
                    tx_busy(k)       = false;
                end
        end
        tx_state_trace(k) = state;
    end
end
