//==============================================================================
// Module      : tx_parity_gen
// Project     : PacketGuard-RTL2GDSII
// Description : Combinational systematic Hamming (15,11) parity generator.
//               Computes P[3:0] from 11-bit data using the specification XOR
//               equations when enabled; gates input data low when disabled to
//               reduce dynamic switching power.
//==============================================================================

module tx_parity_gen (
    input  logic        enable_i,
    input  logic [10:0] data_i,
    output logic [3:0]  parity_o,
    output logic        done_o
);

    logic [10:0] gated_data;

    // Gate data lines when idle to suppress unnecessary XOR toggling
    assign gated_data = enable_i ? data_i : 11'h000;

    always_comb begin
        parity_o[3] = gated_data[0] ^ gated_data[1] ^ gated_data[2] ^ gated_data[4] ^
                      gated_data[6] ^ gated_data[7] ^ gated_data[10];
        parity_o[2] = gated_data[2] ^ gated_data[3] ^ gated_data[4] ^ gated_data[5] ^
                      gated_data[7] ^ gated_data[9] ^ gated_data[10];
        parity_o[1] = gated_data[1] ^ gated_data[2] ^ gated_data[3] ^ gated_data[4] ^
                      gated_data[6] ^ gated_data[8] ^ gated_data[9];
        parity_o[0] = gated_data[0] ^ gated_data[1] ^ gated_data[2] ^ gated_data[3] ^
                      gated_data[5] ^ gated_data[7] ^ gated_data[8];
        done_o      = enable_i;
    end

endmodule
