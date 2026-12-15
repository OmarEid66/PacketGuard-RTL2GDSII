//==============================================================================
// Module      : transceiver_top
// Project     : PacketGuard-RTL2GDSII
// Description : Top-level Hamming (15,11) error-detecting packet transceiver.
//               Integrates the TX transmitter (tx) and RX receiver (rx) per
//               Figure 1 of the ASIC project specification.
//==============================================================================

module transceiver_top (
    input  wire        clk,
    input  wire        rst_n,
    // Transmitter user interface
    input  wire        tx_start,
    input  wire [10:0] tx_data_i,
    output wire        tx_busy,
    // Physical link interface
    output wire [14:0] tx_link_out,
    input  wire [14:0] rx_link_in,
    // Receiver user interface
    output wire [10:0] rx_data,
    output wire        rx_valid,
    output wire        rx_error
);

    tx u_tx (
        .clk         (clk),
        .rst_n       (rst_n),
        .tx_start    (tx_start),
        .tx_data_i   (tx_data_i),
        .tx_busy     (tx_busy),
        .tx_link_out (tx_link_out)
    );

    rx u_rx (
        .clk        (clk),
        .rst_n      (rst_n),
        .rx_link_in (rx_link_in),
        .rx_data    (rx_data),
        .rx_valid   (rx_valid),
        .rx_error   (rx_error)
    );

endmodule
