//==============================================================================
// Module      : parity_gen (file: parity_calc.v)
// Project     : PacketGuard-RTL2GDSII
// Description : Combinational Hamming (15,11) parity recomputation block for
//               the receiver. Recomputes expected parity bits P[3:0] from the
//               received 11-bit data field so rx_controller can form the 4-bit
//               error-detection syndrome.
//==============================================================================

module parity_gen (
    input  wire [10:0] data,   // Received 11-bit data slice rx_link_in[14:4]
    output wire [3:0]  parity  // Recomputed Hamming (15,11) parity bits P[3:0]
);

    // Systematic Hamming (15,11) parity equations (Spec Section 2a)
    assign parity[3] = data[0] ^ data[1] ^ data[2] ^ data[4] ^ data[6] ^ data[7]  ^ data[10];
    assign parity[2] = data[2] ^ data[3] ^ data[4] ^ data[5] ^ data[7] ^ data[9]  ^ data[10];
    assign parity[1] = data[1] ^ data[2] ^ data[3] ^ data[4] ^ data[6] ^ data[8]  ^ data[9];
    assign parity[0] = data[0] ^ data[1] ^ data[2] ^ data[3] ^ data[5] ^ data[7]  ^ data[8];

endmodule