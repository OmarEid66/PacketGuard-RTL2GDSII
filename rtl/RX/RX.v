module rx (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [14:0] rx_link_in,
    output wire [10:0] rx_data,
    output wire        rx_valid,     // 1-cycle pulse
    output wire        rx_error      // 1-cycle pulse
);

    wire [3:0] calc_par;

    parity_gen u_parity_gen (
        .data   (rx_link_in[14:4]),
        .parity (calc_par)
    );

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