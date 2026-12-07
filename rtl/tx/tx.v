//==============================================================================
// Module      : tx
// Project     : PacketGuard-RTL2GDSII
// Description : Top-level Hamming (15,11) error-detecting packet transmitter.
//               Integrates tx_ctrl (Control Unit) and tx_parity_gen (Parity Gen)
//               per the TX architecture schematic and ASIC project spec.
//==============================================================================

module tx (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        tx_start,
    input  wire [10:0] tx_data_i,
    output wire        tx_busy,
    output wire [14:0] tx_link_out
);

    wire       parity_enable;
    wire       parity_done;
    wire [3:0] parity_output;

    tx_parity_gen u_tx_parity_gen (
        .enable_i (parity_enable),
        .data_i   (tx_data_i),
        .parity_o (parity_output),
        .done_o   (parity_done)
    );

    tx_ctrl u_tx_ctrl (
        .clk             (clk),
        .rst_n           (rst_n),
        .tx_start        (tx_start),
        .tx_data_i       (tx_data_i),
        .parity_done_i   (parity_done),
        .parity_i        (parity_output),
        .parity_enable_o (parity_enable),
        .tx_busy         (tx_busy),
        .tx_link_out     (tx_link_out)
    );

endmodule
