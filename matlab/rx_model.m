function [rx_data, rx_valid, rx_error, rx_syndrome, rx_state_trace] = rx_model(rx_link_in_vec, use_builtin)
%RX_MODEL Cycle-accurate golden model of the PacketGuard RX module.
%
%   [rx_data, rx_valid, rx_error, rx_syndrome, rx_state_trace] = rx_model(rx_link_in_vec, use_builtin)
%
%   Matches rtl/RX/RX.v, RX_controller.v, and parity_calc.v cycle-for-cycle:
%     - RX_IDLE (0):
%         * If word_err == 1 (non-zero syndrome across all 15 header bits):
%           assert rx_error=1, rx_valid=0, stay in RX_IDLE.
%         * Else if DATA[10:0] == 11'h7EB: valid header detected -> assert
%           rx_valid=1, rx_error=0, transition to RX_DATA.
%         * Else (15'h0000 IDLE or clean non-header word): stay in RX_IDLE
%           with rx_valid=0, rx_error=0.
%     - RX_DATA (1):
%         * Captures DATA[10:0] onto rx_data.
%         * If word_err == 0: assert rx_valid=1, rx_error=0.
%         * If word_err == 1: assert rx_valid=0, rx_error=1.
%         * Unconditionally returns to RX_IDLE so payload==11'h7EB cannot
%           falsely re-trigger header detection.
%
%   Inputs:
%     rx_link_in_vec - 1xN or Nx1 uint16 15-bit physical link input stream
%     use_builtin    - Optional logical flag (default: true)
%
%   Outputs:
%     rx_data        - Nx1 uint16 11-bit output data
%     rx_valid       - Nx1 logical valid pulse (asserted on clean HDR and PAYLOAD)
%     rx_error       - Nx1 logical error pulse (header or payload error)
%     rx_syndrome    - Nx1 uint8 4-bit syndrome S[3:0] per cycle
%     rx_state_trace - Nx1 uint8 FSM state after each clock edge (0,1)

    if nargin < 2
        use_builtin = true;
    end

    link_col = uint16(rx_link_in_vec(:));
    n = numel(link_col);

    RX_IDLE = uint8(0);
    RX_DATA = uint8(1);

    HDR_DATA = uint16(hex2dec('7EB'));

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
        word_data = data_fields(k);
        word_err  = err_all(k);

        valid_now = false;
        err_now   = false;

        switch state
            case RX_IDLE
                if word_err
                    err_now = true;
                    state   = RX_IDLE;
                elseif word_data == HDR_DATA
                    valid_now = true;
                    state     = RX_DATA;
                else
                    state = RX_IDLE;
                end

            case RX_DATA
                rx_data_reg = word_data;
                if ~word_err
                    valid_now = true;
                else
                    err_now = true;
                end
                state = RX_IDLE;
        end

        rx_data(k)        = rx_data_reg;
        rx_valid(k)       = valid_now;
        rx_error(k)       = err_now;
        rx_state_trace(k) = state;
    end
end
