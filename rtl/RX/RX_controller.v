//==============================================================================
// Module      : rx_controller
// Project     : PacketGuard-RTL2GDSII
// Description : Receiver control unit implementing the 2-state RX FSM
//               (RX_IDLE <-> RX_DATA), start-of-frame header matching, 4-bit
//               Hamming syndrome verification, and registered RX outputs.
//==============================================================================

module rx_controller (
    input  wire        clk,
    input  wire        rst_n,       // Active-low asynchronous reset
    input  wire [14:0] rx_link_in,  // Incoming codeword {DATA[10:0], P[3:0]}
    input  wire [3:0]  calc_par,    // Recomputed parity from parity_gen
    output reg  [10:0] rx_data,     // Captured 11-bit payload data
    output reg         rx_valid,    // 1-cycle pulse
    output reg         rx_error     // 1-cycle pulse
);

    // Synchronization header pattern and FSM state encodings
    localparam [10:0] HDR_DATA = 11'h7EB;
    localparam        RX_IDLE  = 1'b0,
                      RX_DATA  = 1'b1;

    reg state, next_state;

    // Registered next-cycle output values
    reg [10:0] rx_data_nxt;
    reg        rx_valid_nxt;
    reg        rx_error_nxt;

    // Unpack systematic codeword fields: {DATA[10:0], PARITY[3:0]}
    wire [10:0] link_data = rx_link_in[14:4];
    wire [3:0]  link_par  = rx_link_in[3:0];

    // Syndrome check: non-zero syndrome indicates 1-bit or 2-bit error
    wire [3:0] syndrome  = calc_par ^ link_par;
    wire       word_err  = |syndrome;
    wire       hdr_match = (link_data == HDR_DATA);

    // State register with active-low asynchronous reset
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) state <= RX_IDLE;
        else        state <= next_state;
    end

    // Next-state logic
    always @(*) begin
        next_state = state;
        case (state)
            // Advance to RX_DATA only when a valid, error-free header arrives
            RX_IDLE: if (hdr_match && !word_err) next_state = RX_DATA;
            // Always return to RX_IDLE after the 1-cycle payload slot so a
            // payload equal to 11'h7EB cannot falsely re-trigger framing
            RX_DATA: next_state = RX_IDLE;          // unconditional
            default: next_state = RX_IDLE;
        endcase
    end

    // Output logic
    always @(*) begin
        rx_data_nxt  = rx_data;      // default
        rx_valid_nxt = 1'b0;
        rx_error_nxt = 1'b0;
        case (state)
            RX_IDLE: begin
                // Flag any 1-bit/2-bit syndrome error across all 15 header bits;
                // otherwise assert rx_valid when a clean 11'h7EB header arrives
                if (word_err) begin
                    rx_error_nxt = 1'b1;
                end else if (hdr_match) begin
                    rx_valid_nxt = 1'b1;
                end
            end
            RX_DATA: begin
                // Capture payload slice and assert valid or error from syndrome
                rx_data_nxt = link_data;
                if (!word_err) rx_valid_nxt = 1'b1;
                else           rx_error_nxt = 1'b1;
            end
            default: ;
        endcase
    end

    // Synchronous output registers for glitch-free downstream timing
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rx_data  <= 11'h000;
            rx_valid <= 1'b0;
            rx_error <= 1'b0;
        end else begin
            rx_data  <= rx_data_nxt;
            rx_valid <= rx_valid_nxt;
            rx_error <= rx_error_nxt;
        end
    end

endmodule