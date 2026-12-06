function [rx_data, rx_valid, rx_error, rx_syndrome, rx_state_trace] = rx_model(rx_link_in_vec, use_builtin)
%RX_MODEL Cycle-accurate golden model of the PacketGuard RX module.
%
%   [rx_data, rx_valid, rx_error, rx_syndrome, rx_state_trace] = rx_model(rx_link_in_vec, use_builtin)
%
%   Behavioral Policy:
%     - RX_IDLE (0):
%         * If rx_link_in == 15'h0000: stay in RX_IDLE (valid=0, error=0).
%         * Else if word_err == 0 and DATA[10:0] == 11'h7EB: valid header
%           detected -> transition to RX_PAYLOAD (valid=0, error=0).
%         * Else (corrupted header data/parity or unexpected non-zero word):
%           assert rx_error=1, valid=0, and transition to RX_SKIP_PAYLOAD so
%           the orphaned payload cycle is discarded before monitoring again.
%     - RX_PAYLOAD (1):
%         * Recomputes Hamming syndrome on incoming payload word.
%         * If word_err == 0: capture rx_data <= DATA[10:0], assert rx_valid=1,
%           rx_error=0; return to RX_IDLE.
%         * If word_err == 1: hold previous rx_data, assert rx_valid=0,
%           rx_error=1; return to RX_IDLE.
%     - RX_SKIP_PAYLOAD (2):
%         * Ignores the payload word following a corrupted header, holds
%           previous rx_data, keeps rx_valid=0 and rx_error=0, returns to RX_IDLE.
%
%   Inputs:
%     rx_link_in_vec - 1xN or Nx1 uint16 15-bit physical link input stream
%     use_builtin    - Optional logical flag (default: true)
%
%   Outputs:
%     rx_data        - Nx1 uint16 11-bit output data (held across idle/error)
%     rx_valid       - Nx1 logical payload-valid pulse
%     rx_error       - Nx1 logical error pulse (header or payload error)
%     rx_syndrome    - Nx1 uint8 4-bit syndrome S[3:0] per cycle
%     rx_state_trace - Nx1 uint8 FSM state after each clock edge (0,1,2)

    if nargin < 2
        use_builtin = true;
    end

    link_col = uint16(rx_link_in_vec(:));
    n = numel(link_col);

    RX_IDLE         = uint8(0);
    RX_PAYLOAD      = uint8(1);
    RX_SKIP_PAYLOAD = uint8(2);

    IDLE_WORD = uint16(0);
    HDR_DATA  = uint16(hex2dec('7EB'));

    % Vectorized syndrome check across all cycles for clean reference clarity
    [data_fields, syn_all, err_all] = hamming15_11_decode(link_col, use_builtin);

    state       = RX_IDLE;
    rx_data_reg = uint16(0);

    rx_data        = zeros(n, 1, 'uint16');
    rx_valid       = false(n, 1);
    rx_error       = false(n, 1);
    rx_syndrome    = syn_all;
    rx_state_trace = zeros(n, 1, 'uint8');

    for k = 1:n
        word      = link_col(k);
        word_data = data_fields(k);
        word_err  = err_all(k);

        valid_now = false;
        err_now   = false;

        switch state
            case RX_IDLE
                if word == IDLE_WORD
                    state = RX_IDLE;
                elseif (~word_err) && (word_data == HDR_DATA)
                    state = RX_PAYLOAD;
                else
                    err_now = true;
                    state   = RX_SKIP_PAYLOAD;
                end

            case RX_PAYLOAD
                if ~word_err
                    rx_data_reg = word_data;
                    valid_now   = true;
                else
                    err_now = true;
                end
                state = RX_IDLE;

            case RX_SKIP_PAYLOAD
                state = RX_IDLE;
        end

        rx_data(k)        = rx_data_reg;
        rx_valid(k)       = valid_now;
        rx_error(k)       = err_now;
        rx_state_trace(k) = state;
    end
end
