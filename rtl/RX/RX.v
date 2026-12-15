//==============================================================================
// Module      : rx
// Project     : PacketGuard-RTL2GDSII
// Description : Top-level Hamming (15,11) error-detecting packet receiver.
//               Connects the combinational parity recomputation block
//               (parity_gen) with the synchronous RX FSM and syndrome checker
//               (rx_controller).
//==============================================================================

module rx (
    input  wire        clk,
    input  wire        rst_n,       // Active-low asynchronous reset
    input  wire [14:0] rx_link_in,  // Incoming codeword {DATA[10:0], P[3:0]}
    output wire [10:0] rx_data,     // Decoded 11-bit payload data
    output wire        rx_valid,    // 1-cycle pulse
    output wire        rx_error     // 1-cycle pulse
);

    // Parity recomputed from the upper 11 data bits of the received codeword
    wire [3:0] calc_par;

    // Recompute expected parity from DATA[10:0] slice rx_link_in[14:4]
    parity_gen u_parity_gen (
        .data   (rx_link_in[14:4]),
        .parity (calc_par)
    );

    // Frame synchronization, syndrome checking, and registered output control
    rx_controller u_rx_controller (
        .clk        (clk),
        .rst_n      (rst_n),
        .rx_link_in (rx_link_in),
        .calc_par   (calc_par),
        .rx_data    (rx_data),
        .rx_valid   (rx_valid),
        .rx_error   (rx_error)
    );

endmodule