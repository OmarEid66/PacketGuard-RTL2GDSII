/////////////////////////////////////////////////////////////
// Created by: Synopsys DC Ultra(TM) in wire load mode
// Version   : K-2015.06
// Date      : Tue Dec 22 03:40:05 2026
/////////////////////////////////////////////////////////////


module tx_parity_gen ( enable_i, data_i, parity_o, done_o );
  input [10:0] data_i;
  output [3:0] parity_o;
  input enable_i;
  output done_o;
  wire   n1, n2, n3, n4, n5, n6, n7, n8, n9, n10, n11, n12, n13, n14, n15, n16,
         n17, n18, n19, n20, n21, n22, n23, n24, n25, n26, n27;

  INV_X1 U2 ( .A(data_i[6]), .ZN(n1) );
  INV_X1 U3 ( .A(data_i[4]), .ZN(n9) );
  OAI221_X1 U4 ( .B1(data_i[6]), .B2(data_i[4]), .C1(n1), .C2(n9), .A(enable_i), .ZN(n19) );
  NAND2_X1 U5 ( .A1(data_i[10]), .A2(enable_i), .ZN(n2) );
  XOR2_X1 U6 ( .A(n19), .B(n2), .Z(n4) );
  INV_X1 U7 ( .A(data_i[1]), .ZN(n3) );
  INV_X1 U8 ( .A(data_i[2]), .ZN(n10) );
  OAI221_X1 U9 ( .B1(data_i[1]), .B2(data_i[2]), .C1(n3), .C2(n10), .A(
        enable_i), .ZN(n18) );
  XNOR2_X1 U10 ( .A(n4), .B(n18), .ZN(n6) );
  INV_X1 U11 ( .A(data_i[0]), .ZN(n5) );
  INV_X1 U12 ( .A(data_i[7]), .ZN(n8) );
  OAI221_X1 U13 ( .B1(data_i[0]), .B2(data_i[7]), .C1(n5), .C2(n8), .A(
        enable_i), .ZN(n24) );
  XNOR2_X1 U14 ( .A(n6), .B(n24), .ZN(parity_o[3]) );
  INV_X1 U15 ( .A(data_i[5]), .ZN(n7) );
  INV_X1 U16 ( .A(data_i[3]), .ZN(n21) );
  OAI221_X1 U17 ( .B1(data_i[5]), .B2(data_i[3]), .C1(n7), .C2(n21), .A(
        enable_i), .ZN(n26) );
  AOI22_X1 U18 ( .A1(data_i[7]), .A2(data_i[4]), .B1(n9), .B2(n8), .ZN(n13) );
  INV_X1 U19 ( .A(data_i[10]), .ZN(n11) );
  AOI22_X1 U20 ( .A1(data_i[2]), .A2(data_i[10]), .B1(n11), .B2(n10), .ZN(n12)
         );
  XOR2_X1 U21 ( .A(n13), .B(n12), .Z(n15) );
  NAND2_X1 U22 ( .A1(data_i[9]), .A2(n15), .ZN(n14) );
  OAI211_X1 U23 ( .C1(data_i[9]), .C2(n15), .A(enable_i), .B(n14), .ZN(n16) );
  XOR2_X1 U24 ( .A(n26), .B(n16), .Z(parity_o[2]) );
  NAND2_X1 U25 ( .A1(data_i[8]), .A2(enable_i), .ZN(n17) );
  XOR2_X1 U26 ( .A(n18), .B(n17), .Z(n25) );
  XNOR2_X1 U27 ( .A(n25), .B(n19), .ZN(n23) );
  INV_X1 U28 ( .A(data_i[9]), .ZN(n20) );
  OAI221_X1 U29 ( .B1(data_i[3]), .B2(data_i[9]), .C1(n21), .C2(n20), .A(
        enable_i), .ZN(n22) );
  XNOR2_X1 U30 ( .A(n23), .B(n22), .ZN(parity_o[1]) );
  XNOR2_X1 U31 ( .A(n25), .B(n24), .ZN(n27) );
  XNOR2_X1 U32 ( .A(n27), .B(n26), .ZN(parity_o[0]) );
endmodule


module SNPS_CLOCK_GATE_HIGH_tx_ctrl ( CLK, EN, ENCLK, TE );
  input CLK, EN, TE;
  output ENCLK;


  CLKGATETST_X1 latch ( .CK(CLK), .E(EN), .SE(TE), .GCK(ENCLK) );
endmodule


module tx_ctrl ( clk, rst_n, tx_start, tx_data_i, parity_done_i, parity_i, 
        parity_enable_o, tx_busy, tx_link_out );
  input [10:0] tx_data_i;
  input [3:0] parity_i;
  output [14:0] tx_link_out;
  input clk, rst_n, tx_start, parity_done_i;
  output parity_enable_o, tx_busy;
  wire   state_1_, N40, N41, N42, N43, N44, N45, N46, N47, N48, N49, N50, N51,
         N52, N53, N54, N55, net14065, n1, n2, n3, n4, n5, n6, n7, n8, n9, n10,
         n11, n12, n13, n14, n15, n16, n17;
  wire   [3:0] tx_parity_reg;
  wire   [10:0] tx_data_reg;

  SNPS_CLOCK_GATE_HIGH_tx_ctrl clk_gate_tx_parity_reg_reg ( .CLK(clk), .EN(n4), 
        .ENCLK(net14065), .TE(1'b0) );
  DFFR_X1 tx_link_out_reg_14_ ( .D(N54), .CK(clk), .RN(rst_n), .Q(
        tx_link_out[14]) );
  DFFR_X1 tx_link_out_reg_13_ ( .D(N53), .CK(clk), .RN(rst_n), .Q(
        tx_link_out[13]) );
  DFFR_X1 tx_link_out_reg_12_ ( .D(N52), .CK(clk), .RN(rst_n), .Q(
        tx_link_out[12]) );
  DFFR_X1 tx_link_out_reg_11_ ( .D(N51), .CK(clk), .RN(rst_n), .Q(
        tx_link_out[11]) );
  DFFR_X1 tx_link_out_reg_10_ ( .D(N50), .CK(clk), .RN(rst_n), .Q(
        tx_link_out[10]) );
  DFFR_X1 tx_link_out_reg_9_ ( .D(N49), .CK(clk), .RN(rst_n), .Q(
        tx_link_out[9]) );
  DFFR_X1 tx_link_out_reg_8_ ( .D(N48), .CK(clk), .RN(rst_n), .Q(
        tx_link_out[8]) );
  DFFR_X1 tx_link_out_reg_7_ ( .D(N47), .CK(clk), .RN(rst_n), .Q(
        tx_link_out[7]) );
  DFFR_X1 tx_link_out_reg_6_ ( .D(N46), .CK(clk), .RN(rst_n), .Q(
        tx_link_out[6]) );
  DFFR_X1 tx_link_out_reg_5_ ( .D(N45), .CK(clk), .RN(rst_n), .Q(
        tx_link_out[5]) );
  DFFR_X1 tx_link_out_reg_4_ ( .D(N44), .CK(clk), .RN(rst_n), .Q(
        tx_link_out[4]) );
  DFFR_X1 tx_link_out_reg_3_ ( .D(N43), .CK(clk), .RN(rst_n), .Q(
        tx_link_out[3]) );
  DFFR_X1 tx_link_out_reg_2_ ( .D(N42), .CK(clk), .RN(rst_n), .Q(
        tx_link_out[2]) );
  DFFR_X1 tx_link_out_reg_1_ ( .D(N41), .CK(clk), .RN(rst_n), .Q(
        tx_link_out[1]) );
  DFFR_X1 tx_link_out_reg_0_ ( .D(N40), .CK(clk), .RN(rst_n), .Q(
        tx_link_out[0]) );
  DFFR_X1 tx_busy_reg ( .D(N55), .CK(clk), .RN(rst_n), .Q(tx_busy) );
  DFFR_X1 state_reg_1_ ( .D(n2), .CK(clk), .RN(rst_n), .Q(state_1_) );
  DFFR_X1 state_reg_0_ ( .D(n4), .CK(clk), .RN(rst_n), .QN(n17) );
  DFFR_X1 tx_parity_reg_reg_3_ ( .D(parity_i[3]), .CK(net14065), .RN(rst_n), 
        .Q(tx_parity_reg[3]) );
  DFFR_X1 tx_parity_reg_reg_2_ ( .D(parity_i[2]), .CK(net14065), .RN(rst_n), 
        .Q(tx_parity_reg[2]) );
  DFFR_X1 tx_parity_reg_reg_1_ ( .D(parity_i[1]), .CK(net14065), .RN(rst_n), 
        .Q(tx_parity_reg[1]) );
  DFFR_X1 tx_parity_reg_reg_0_ ( .D(parity_i[0]), .CK(net14065), .RN(rst_n), 
        .Q(tx_parity_reg[0]) );
  DFFR_X1 tx_data_reg_reg_10_ ( .D(tx_data_i[10]), .CK(net14065), .RN(rst_n), 
        .Q(tx_data_reg[10]) );
  DFFR_X1 tx_data_reg_reg_9_ ( .D(tx_data_i[9]), .CK(net14065), .RN(rst_n), 
        .Q(tx_data_reg[9]) );
  DFFR_X1 tx_data_reg_reg_8_ ( .D(tx_data_i[8]), .CK(net14065), .RN(rst_n), 
        .Q(tx_data_reg[8]) );
  DFFR_X1 tx_data_reg_reg_7_ ( .D(tx_data_i[7]), .CK(net14065), .RN(rst_n), 
        .Q(tx_data_reg[7]) );
  DFFR_X1 tx_data_reg_reg_6_ ( .D(tx_data_i[6]), .CK(net14065), .RN(rst_n), 
        .Q(tx_data_reg[6]) );
  DFFR_X1 tx_data_reg_reg_5_ ( .D(tx_data_i[5]), .CK(net14065), .RN(rst_n), 
        .Q(tx_data_reg[5]) );
  DFFR_X1 tx_data_reg_reg_4_ ( .D(tx_data_i[4]), .CK(net14065), .RN(rst_n), 
        .Q(tx_data_reg[4]) );
  DFFR_X1 tx_data_reg_reg_3_ ( .D(tx_data_i[3]), .CK(net14065), .RN(rst_n), 
        .Q(tx_data_reg[3]) );
  DFFR_X1 tx_data_reg_reg_2_ ( .D(tx_data_i[2]), .CK(net14065), .RN(rst_n), 
        .Q(tx_data_reg[2]) );
  DFFR_X1 tx_data_reg_reg_1_ ( .D(tx_data_i[1]), .CK(net14065), .RN(rst_n), 
        .Q(tx_data_reg[1]) );
  DFFR_X1 tx_data_reg_reg_0_ ( .D(tx_data_i[0]), .CK(net14065), .RN(rst_n), 
        .Q(tx_data_reg[0]) );
  OR2_X1 U3 ( .A1(state_1_), .A2(n17), .ZN(n1) );
  INV_X1 U4 ( .A(n1), .ZN(n2) );
  INV_X1 U5 ( .A(n1), .ZN(n3) );
  CLKBUF_X1 U6 ( .A(parity_enable_o), .Z(n4) );
  AND2_X1 U7 ( .A1(n17), .A2(tx_start), .ZN(parity_enable_o) );
  OR2_X1 U9 ( .A1(n4), .A2(n2), .ZN(N55) );
  AOI21_X1 U10 ( .B1(n2), .B2(tx_data_reg[10]), .A(parity_enable_o), .ZN(n5)
         );
  INV_X1 U11 ( .A(n5), .ZN(N54) );
  AOI21_X1 U12 ( .B1(n3), .B2(tx_data_reg[9]), .A(parity_enable_o), .ZN(n6) );
  INV_X1 U13 ( .A(n6), .ZN(N53) );
  AOI21_X1 U14 ( .B1(n2), .B2(tx_data_reg[8]), .A(parity_enable_o), .ZN(n7) );
  INV_X1 U15 ( .A(n7), .ZN(N52) );
  AOI21_X1 U16 ( .B1(n3), .B2(tx_data_reg[7]), .A(parity_enable_o), .ZN(n8) );
  INV_X1 U17 ( .A(n8), .ZN(N51) );
  AOI21_X1 U18 ( .B1(n2), .B2(tx_data_reg[6]), .A(parity_enable_o), .ZN(n9) );
  INV_X1 U19 ( .A(n9), .ZN(N50) );
  AOI21_X1 U20 ( .B1(n3), .B2(tx_data_reg[5]), .A(parity_enable_o), .ZN(n10)
         );
  INV_X1 U21 ( .A(n10), .ZN(N49) );
  AND2_X1 U22 ( .A1(n3), .A2(tx_data_reg[4]), .ZN(N48) );
  AOI21_X1 U23 ( .B1(n2), .B2(tx_data_reg[3]), .A(parity_enable_o), .ZN(n11)
         );
  INV_X1 U24 ( .A(n11), .ZN(N47) );
  AND2_X1 U25 ( .A1(n2), .A2(tx_data_reg[2]), .ZN(N46) );
  AOI21_X1 U26 ( .B1(n3), .B2(tx_data_reg[1]), .A(n4), .ZN(n12) );
  INV_X1 U27 ( .A(n12), .ZN(N45) );
  AOI21_X1 U28 ( .B1(n2), .B2(tx_data_reg[0]), .A(n4), .ZN(n13) );
  INV_X1 U29 ( .A(n13), .ZN(N44) );
  AOI21_X1 U30 ( .B1(n3), .B2(tx_parity_reg[3]), .A(n4), .ZN(n14) );
  INV_X1 U31 ( .A(n14), .ZN(N43) );
  AOI21_X1 U32 ( .B1(n2), .B2(tx_parity_reg[2]), .A(n4), .ZN(n15) );
  INV_X1 U33 ( .A(n15), .ZN(N42) );
  AOI21_X1 U34 ( .B1(n3), .B2(tx_parity_reg[1]), .A(n4), .ZN(n16) );
  INV_X1 U35 ( .A(n16), .ZN(N41) );
  AND2_X1 U36 ( .A1(n3), .A2(tx_parity_reg[0]), .ZN(N40) );
endmodule


module tx ( clk, rst_n, tx_start, tx_data_i, tx_busy, tx_link_out );
  input [10:0] tx_data_i;
  output [14:0] tx_link_out;
  input clk, rst_n, tx_start;
  output tx_busy;
  wire   parity_enable;
  wire   [3:0] parity_output;

  tx_parity_gen u_tx_parity_gen ( .enable_i(parity_enable), .data_i(tx_data_i), 
        .parity_o(parity_output) );
  tx_ctrl u_tx_ctrl ( .clk(clk), .rst_n(rst_n), .tx_start(tx_start), 
        .tx_data_i(tx_data_i), .parity_done_i(1'b0), .parity_i(parity_output), 
        .parity_enable_o(parity_enable), .tx_busy(tx_busy), .tx_link_out(
        tx_link_out) );
endmodule


module parity_gen ( data, parity );
  input [10:0] data;
  output [3:0] parity;
  wire   n1, n2, n3, n4, n5, n6, n7, n8, n9, n10, n11, n12, n13, n14;

  XOR2_X1 U1 ( .A(data[3]), .B(data[5]), .Z(n5) );
  XNOR2_X1 U2 ( .A(data[9]), .B(n5), .ZN(n4) );
  XOR2_X1 U3 ( .A(data[4]), .B(data[2]), .Z(n2) );
  XNOR2_X1 U4 ( .A(data[10]), .B(data[7]), .ZN(n1) );
  XNOR2_X1 U5 ( .A(n2), .B(n1), .ZN(n3) );
  XNOR2_X1 U6 ( .A(n4), .B(n3), .ZN(parity[2]) );
  XOR2_X1 U7 ( .A(data[7]), .B(data[0]), .Z(n12) );
  XNOR2_X1 U8 ( .A(n5), .B(n12), .ZN(n6) );
  XNOR2_X1 U9 ( .A(data[2]), .B(data[1]), .ZN(n11) );
  XNOR2_X1 U10 ( .A(data[8]), .B(n11), .ZN(n7) );
  XNOR2_X1 U11 ( .A(n6), .B(n7), .ZN(parity[0]) );
  XOR2_X1 U12 ( .A(data[4]), .B(data[6]), .Z(n10) );
  XOR2_X1 U13 ( .A(n10), .B(n7), .Z(n9) );
  XNOR2_X1 U14 ( .A(data[9]), .B(data[3]), .ZN(n8) );
  XNOR2_X1 U15 ( .A(n9), .B(n8), .ZN(parity[1]) );
  XNOR2_X1 U16 ( .A(n11), .B(n10), .ZN(n14) );
  XNOR2_X1 U17 ( .A(data[10]), .B(n12), .ZN(n13) );
  XNOR2_X1 U18 ( .A(n14), .B(n13), .ZN(parity[3]) );
endmodule


module SNPS_CLOCK_GATE_HIGH_rx_controller ( CLK, EN, ENCLK, TE );
  input CLK, EN, TE;
  output ENCLK;


  CLKGATETST_X1 latch ( .CK(CLK), .E(EN), .SE(TE), .GCK(ENCLK) );
endmodule


module rx_controller ( clk, rst_n, rx_link_in, calc_par, rx_data, rx_valid, 
        rx_error );
  input [14:0] rx_link_in;
  input [3:0] calc_par;
  output [10:0] rx_data;
  input clk, rst_n;
  output rx_valid, rx_error;
  wire   state, rx_valid_nxt, rx_error_nxt, net14047, n12, n1, n2, n3, n4, n5,
         n6, n7, n8, n9, n10;

  SNPS_CLOCK_GATE_HIGH_rx_controller clk_gate_rx_data_reg ( .CLK(clk), .EN(
        state), .ENCLK(net14047), .TE(1'b0) );
  DFFR_X1 state_reg ( .D(n12), .CK(clk), .RN(rst_n), .Q(state), .QN(n10) );
  DFFR_X1 rx_valid_reg ( .D(rx_valid_nxt), .CK(clk), .RN(rst_n), .Q(rx_valid)
         );
  DFFR_X1 rx_error_reg ( .D(rx_error_nxt), .CK(clk), .RN(rst_n), .Q(rx_error)
         );
  DFFR_X1 rx_data_reg_10_ ( .D(rx_link_in[14]), .CK(net14047), .RN(rst_n), .Q(
        rx_data[10]) );
  DFFR_X1 rx_data_reg_9_ ( .D(rx_link_in[13]), .CK(net14047), .RN(rst_n), .Q(
        rx_data[9]) );
  DFFR_X1 rx_data_reg_8_ ( .D(rx_link_in[12]), .CK(net14047), .RN(rst_n), .Q(
        rx_data[8]) );
  DFFR_X1 rx_data_reg_7_ ( .D(rx_link_in[11]), .CK(net14047), .RN(rst_n), .Q(
        rx_data[7]) );
  DFFR_X1 rx_data_reg_6_ ( .D(rx_link_in[10]), .CK(net14047), .RN(rst_n), .Q(
        rx_data[6]) );
  DFFR_X1 rx_data_reg_5_ ( .D(rx_link_in[9]), .CK(net14047), .RN(rst_n), .Q(
        rx_data[5]) );
  DFFR_X1 rx_data_reg_4_ ( .D(rx_link_in[8]), .CK(net14047), .RN(rst_n), .Q(
        rx_data[4]) );
  DFFR_X1 rx_data_reg_3_ ( .D(rx_link_in[7]), .CK(net14047), .RN(rst_n), .Q(
        rx_data[3]) );
  DFFR_X1 rx_data_reg_2_ ( .D(rx_link_in[6]), .CK(net14047), .RN(rst_n), .Q(
        rx_data[2]) );
  DFFR_X1 rx_data_reg_1_ ( .D(rx_link_in[5]), .CK(net14047), .RN(rst_n), .Q(
        rx_data[1]) );
  DFFR_X1 rx_data_reg_0_ ( .D(rx_link_in[4]), .CK(net14047), .RN(rst_n), .Q(
        rx_data[0]) );
  XNOR2_X1 U4 ( .A(calc_par[3]), .B(rx_link_in[3]), .ZN(n4) );
  XNOR2_X1 U5 ( .A(calc_par[2]), .B(rx_link_in[2]), .ZN(n3) );
  XNOR2_X1 U6 ( .A(calc_par[1]), .B(rx_link_in[1]), .ZN(n2) );
  XNOR2_X1 U7 ( .A(calc_par[0]), .B(rx_link_in[0]), .ZN(n1) );
  NAND4_X1 U8 ( .A1(n4), .A2(n3), .A3(n2), .A4(n1), .ZN(rx_error_nxt) );
  NAND4_X1 U9 ( .A1(rx_link_in[7]), .A2(rx_link_in[12]), .A3(rx_link_in[10]), 
        .A4(rx_link_in[5]), .ZN(n7) );
  NOR2_X1 U10 ( .A1(rx_link_in[8]), .A2(rx_link_in[6]), .ZN(n5) );
  NAND3_X1 U11 ( .A1(rx_link_in[9]), .A2(rx_link_in[11]), .A3(n5), .ZN(n6) );
  NOR2_X1 U12 ( .A1(n7), .A2(n6), .ZN(n8) );
  NAND4_X1 U13 ( .A1(rx_link_in[4]), .A2(rx_link_in[13]), .A3(rx_link_in[14]), 
        .A4(n8), .ZN(n9) );
  AOI21_X1 U14 ( .B1(n9), .B2(n10), .A(rx_error_nxt), .ZN(rx_valid_nxt) );
  NOR3_X1 U15 ( .A1(state), .A2(n9), .A3(rx_error_nxt), .ZN(n12) );
endmodule


module rx ( clk, rst_n, rx_link_in, rx_data, rx_valid, rx_error );
  input [14:0] rx_link_in;
  output [10:0] rx_data;
  input clk, rst_n;
  output rx_valid, rx_error;

  wire   [3:0] calc_par;

  parity_gen u_parity_gen ( .data(rx_link_in[14:4]), .parity(calc_par) );
  rx_controller u_rx_controller ( .clk(clk), .rst_n(rst_n), .rx_link_in(
        rx_link_in), .calc_par(calc_par), .rx_data(rx_data), .rx_valid(
        rx_valid), .rx_error(rx_error) );
endmodule


module transceiver_top ( clk, rst_n, tx_start, tx_data_i, tx_busy, tx_link_out, 
        rx_link_in, rx_data, rx_valid, rx_error );
  input [10:0] tx_data_i;
  output [14:0] tx_link_out;
  input [14:0] rx_link_in;
  output [10:0] rx_data;
  input clk, rst_n, tx_start;
  output tx_busy, rx_valid, rx_error;


  tx u_tx ( .clk(clk), .rst_n(rst_n), .tx_start(tx_start), .tx_data_i(
        tx_data_i), .tx_busy(tx_busy), .tx_link_out(tx_link_out) );
  rx u_rx ( .clk(clk), .rst_n(rst_n), .rx_link_in(rx_link_in), .rx_data(
        rx_data), .rx_valid(rx_valid), .rx_error(rx_error) );
endmodule

