//==============================================================================
// Module      : tx_ctrl
// Project     : PacketGuard-RTL2GDSII
// Description : Transmitter control unit implementing the 3-state TX FSM
//               (TX_IDLE -> TX_HEADER -> TX_PAYLOAD), payload/parity capture,
//               2-word packet framing, and glitch-free registered outputs.
//==============================================================================

module tx_ctrl (
    input  logic        clk,
    input  logic        rst_n,
    input  logic        tx_start,
    input  logic [10:0] tx_data_i,
    input  logic        parity_done_i,
    input  logic [3:0]  parity_i,
    output logic        parity_enable_o,
    output logic        tx_busy,
    output logic [14:0] tx_link_out
);

    // Frame constants per PacketGuard specification:
    // Codeword[14:0] = {DATA[10:0], P[3:0]}
    // HDR data = 11'h7EB => P(11'h7EB) = 4'b1110 (4'hE) => HDR_WORD = 15'h7EBE
    localparam logic [14:0] IDLE_WORD = 15'h0000;
    localparam logic [10:0] HDR_DATA  = 11'h7EB;
    localparam logic [3:0]  HDR_PAR   = 4'hE;
    localparam logic [14:0] HDR_WORD  = {HDR_DATA, HDR_PAR};

    typedef enum logic [1:0] {
        TX_IDLE    = 2'b00,
        TX_HEADER  = 2'b01,
        TX_PAYLOAD = 2'b10
    } tx_state_t;

    tx_state_t   state;
    tx_state_t   next_state;
    logic        capture_en;
    logic [10:0] tx_data_reg;
    logic [3:0]  tx_parity_reg;

    // Next-state logic and parity generator handshake
    always_comb begin
        next_state      = state;
        parity_enable_o = 1'b0;
        capture_en      = 1'b0;

        case (state)
            TX_IDLE: begin
                if (tx_start) begin
                    parity_enable_o = 1'b1;
                    if (parity_done_i) begin
                        capture_en = 1'b1;
                        next_state = TX_HEADER;
                    end
                end
            end

            TX_HEADER: begin
                // Always complete the 2-word frame by proceeding to PAYLOAD
                next_state = TX_PAYLOAD;
            end

            TX_PAYLOAD: begin
                if (tx_start) begin
                    // Support back-to-back packet transmission without idle gap
                    parity_enable_o = 1'b1;
                    if (parity_done_i) begin
                        capture_en = 1'b1;
                        next_state = TX_HEADER;
                    end
                end else begin
                    next_state = TX_IDLE;
                end
            end

            default: begin
                next_state = TX_IDLE;
            end
        endcase
    end

    // State, payload latch, and registered outputs for glitch-free timing
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state         <= TX_IDLE;
            tx_data_reg   <= 11'h000;
            tx_parity_reg <= 4'h0;
            tx_link_out   <= IDLE_WORD;
            tx_busy       <= 1'b0;
        end else begin
            state <= next_state;

            if (capture_en) begin
                tx_data_reg   <= tx_data_i;
                tx_parity_reg <= parity_i;
            end

            case (next_state)
                TX_HEADER: begin
                    tx_link_out <= HDR_WORD;
                    tx_busy     <= 1'b1;
                end

                TX_PAYLOAD: begin
                    tx_link_out <= {tx_data_reg, tx_parity_reg};
                    tx_busy     <= 1'b1;
                end

                default: begin
                    tx_link_out <= IDLE_WORD;
                    tx_busy     <= 1'b0;
                end
            endcase
        end
    end

endmodule
