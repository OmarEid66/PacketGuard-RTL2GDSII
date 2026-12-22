/////////////////////////////////////////////////////////////
// Created by: Synopsys DC Ultra(TM) in wire load mode
// Version   : K-2015.06
// Date      : Wed Dec 23 03:00:32 2026
/////////////////////////////////////////////////////////////


module transceiver_top ( clk, rst_n, tx_start, tx_data_i, tx_busy, tx_link_out, 
        rx_link_in, rx_data, rx_valid, rx_error );
  input [10:0] tx_data_i;
  output [14:0] tx_link_out;
  input [14:0] rx_link_in;
  output [10:0] rx_data;
  input clk, rst_n, tx_start;
  output tx_busy, rx_valid, rx_error;
  wire   u_tx_u_tx_ctrl_N55, u_tx_u_tx_ctrl_N54, u_tx_u_tx_ctrl_N53,
         u_tx_u_tx_ctrl_N52, u_tx_u_tx_ctrl_N51, u_tx_u_tx_ctrl_N50,
         u_tx_u_tx_ctrl_N49, u_tx_u_tx_ctrl_N48, u_tx_u_tx_ctrl_N47,
         u_tx_u_tx_ctrl_N46, u_tx_u_tx_ctrl_N45, u_tx_u_tx_ctrl_N44,
         u_tx_u_tx_ctrl_N43, u_tx_u_tx_ctrl_N42, u_tx_u_tx_ctrl_N41,
         u_tx_u_tx_ctrl_N40, u_rx_u_rx_controller_state, n97, n98, n99, n100,
         n101, n102, n103, n104, n105, n106, n107, n108, n109, n110, n111,
         n112, n113, n114, n115, n116, n117, n118, n119, n120, n121, n122,
         n123, n124, n125, n126, n127, n128, n129, n130, n131, n132, n133,
         n134, n135, n136, n137, n138, n139, n140, n141, n142, n143, n144,
         n145, n146, n147, n148, n149, n150, n151, n152, n153, n154, n155,
         n156, n157, n158, n159, n160, n161, n162, n163, n164, n165, n166,
         n167, n168, n169, n170, n171, n172, n173, n174, n175, n176, n177,
         n178, n179, n180, n181, n182, n183, n184, n185, n186, n187, n188,
         n189, n190, n191, n192, n193, n194, n195, n196, n197, n198, n199,
         n200, n201, n202, n203, n205, n206, n207, n208, n209, n210, n211,
         n212, n213, n214, n215, n216, n217, n218;
  wire   [9:0] u_tx_u_tx_ctrl_tx_data_reg;
  wire   [3:0] u_tx_u_tx_ctrl_tx_parity_reg;
  wire   [1:0] u_tx_u_tx_ctrl_state;

  DFFR_X1 u_tx_u_tx_ctrl_state_reg_0_ ( .D(n125), .CK(clk), .RN(rst_n), .Q(
        u_tx_u_tx_ctrl_state[0]), .QN(n212) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_busy_reg ( .D(u_tx_u_tx_ctrl_N55), .CK(clk), .RN(
        rst_n), .Q(tx_busy) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_link_out_reg_0_ ( .D(u_tx_u_tx_ctrl_N40), .CK(clk), 
        .RN(rst_n), .Q(tx_link_out[0]) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_link_out_reg_1_ ( .D(u_tx_u_tx_ctrl_N41), .CK(clk), 
        .RN(rst_n), .Q(tx_link_out[1]) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_link_out_reg_2_ ( .D(u_tx_u_tx_ctrl_N42), .CK(clk), 
        .RN(rst_n), .Q(tx_link_out[2]) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_link_out_reg_3_ ( .D(u_tx_u_tx_ctrl_N43), .CK(clk), 
        .RN(rst_n), .Q(tx_link_out[3]) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_link_out_reg_4_ ( .D(u_tx_u_tx_ctrl_N44), .CK(clk), 
        .RN(rst_n), .Q(tx_link_out[4]) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_link_out_reg_5_ ( .D(u_tx_u_tx_ctrl_N45), .CK(clk), 
        .RN(rst_n), .Q(tx_link_out[5]) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_link_out_reg_6_ ( .D(u_tx_u_tx_ctrl_N46), .CK(clk), 
        .RN(rst_n), .Q(tx_link_out[6]) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_link_out_reg_7_ ( .D(u_tx_u_tx_ctrl_N47), .CK(clk), 
        .RN(rst_n), .Q(tx_link_out[7]) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_link_out_reg_8_ ( .D(u_tx_u_tx_ctrl_N48), .CK(clk), 
        .RN(rst_n), .Q(tx_link_out[8]) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_link_out_reg_9_ ( .D(u_tx_u_tx_ctrl_N49), .CK(clk), 
        .RN(rst_n), .Q(tx_link_out[9]) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_link_out_reg_10_ ( .D(u_tx_u_tx_ctrl_N50), .CK(clk), .RN(rst_n), .Q(tx_link_out[10]) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_link_out_reg_11_ ( .D(u_tx_u_tx_ctrl_N51), .CK(clk), .RN(rst_n), .Q(tx_link_out[11]) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_link_out_reg_12_ ( .D(u_tx_u_tx_ctrl_N52), .CK(clk), .RN(rst_n), .Q(tx_link_out[12]) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_link_out_reg_13_ ( .D(u_tx_u_tx_ctrl_N53), .CK(clk), .RN(rst_n), .Q(tx_link_out[13]) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_link_out_reg_14_ ( .D(u_tx_u_tx_ctrl_N54), .CK(clk), .RN(rst_n), .Q(tx_link_out[14]) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_data_reg_reg_0_ ( .D(n122), .CK(clk), .RN(rst_n), 
        .Q(u_tx_u_tx_ctrl_tx_data_reg[0]) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_data_reg_reg_1_ ( .D(n121), .CK(clk), .RN(rst_n), 
        .Q(u_tx_u_tx_ctrl_tx_data_reg[1]) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_data_reg_reg_2_ ( .D(n120), .CK(clk), .RN(rst_n), 
        .Q(u_tx_u_tx_ctrl_tx_data_reg[2]) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_data_reg_reg_3_ ( .D(n119), .CK(clk), .RN(rst_n), 
        .Q(u_tx_u_tx_ctrl_tx_data_reg[3]), .QN(n214) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_data_reg_reg_4_ ( .D(n118), .CK(clk), .RN(rst_n), 
        .Q(u_tx_u_tx_ctrl_tx_data_reg[4]) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_data_reg_reg_5_ ( .D(n117), .CK(clk), .RN(rst_n), 
        .Q(u_tx_u_tx_ctrl_tx_data_reg[5]) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_data_reg_reg_6_ ( .D(n116), .CK(clk), .RN(rst_n), 
        .QN(n211) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_data_reg_reg_7_ ( .D(n115), .CK(clk), .RN(rst_n), 
        .QN(n209) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_data_reg_reg_8_ ( .D(n114), .CK(clk), .RN(rst_n), 
        .QN(n208) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_data_reg_reg_9_ ( .D(n113), .CK(clk), .RN(rst_n), 
        .Q(u_tx_u_tx_ctrl_tx_data_reg[9]) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_data_reg_reg_10_ ( .D(n112), .CK(clk), .RN(rst_n), 
        .QN(n207) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_parity_reg_reg_0_ ( .D(n111), .CK(clk), .RN(rst_n), 
        .Q(u_tx_u_tx_ctrl_tx_parity_reg[0]), .QN(n213) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_parity_reg_reg_1_ ( .D(n110), .CK(clk), .RN(rst_n), 
        .Q(u_tx_u_tx_ctrl_tx_parity_reg[1]), .QN(n216) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_parity_reg_reg_2_ ( .D(n109), .CK(clk), .RN(rst_n), 
        .QN(n210) );
  DFFR_X1 u_tx_u_tx_ctrl_tx_parity_reg_reg_3_ ( .D(n108), .CK(clk), .RN(rst_n), 
        .Q(u_tx_u_tx_ctrl_tx_parity_reg[3]), .QN(n215) );
  DFFR_X1 u_rx_u_rx_controller_rx_data_reg_10_ ( .D(n107), .CK(clk), .RN(rst_n), .Q(rx_data[10]) );
  DFFR_X1 u_rx_u_rx_controller_rx_data_reg_9_ ( .D(n106), .CK(clk), .RN(rst_n), 
        .Q(rx_data[9]) );
  DFFR_X1 u_rx_u_rx_controller_rx_data_reg_8_ ( .D(n105), .CK(clk), .RN(rst_n), 
        .Q(rx_data[8]) );
  DFFR_X1 u_rx_u_rx_controller_rx_data_reg_7_ ( .D(n104), .CK(clk), .RN(rst_n), 
        .Q(rx_data[7]) );
  DFFR_X1 u_rx_u_rx_controller_rx_data_reg_6_ ( .D(n103), .CK(clk), .RN(rst_n), 
        .Q(rx_data[6]) );
  DFFR_X1 u_rx_u_rx_controller_rx_data_reg_5_ ( .D(n102), .CK(clk), .RN(rst_n), 
        .Q(rx_data[5]) );
  DFFR_X1 u_rx_u_rx_controller_rx_data_reg_4_ ( .D(n101), .CK(clk), .RN(rst_n), 
        .Q(rx_data[4]) );
  DFFR_X1 u_rx_u_rx_controller_rx_data_reg_3_ ( .D(n100), .CK(clk), .RN(rst_n), 
        .Q(rx_data[3]) );
  DFFR_X1 u_rx_u_rx_controller_rx_data_reg_2_ ( .D(n99), .CK(clk), .RN(rst_n), 
        .Q(rx_data[2]) );
  DFFR_X1 u_rx_u_rx_controller_rx_data_reg_1_ ( .D(n98), .CK(clk), .RN(rst_n), 
        .Q(rx_data[1]) );
  DFFR_X1 u_rx_u_rx_controller_rx_data_reg_0_ ( .D(n97), .CK(clk), .RN(rst_n), 
        .Q(rx_data[0]) );
  DFFS_X1 u_tx_u_tx_ctrl_state_reg_1_ ( .D(n218), .CK(clk), .SN(rst_n), .QN(
        u_tx_u_tx_ctrl_state[1]) );
  DFFRS_X1 u_rx_u_rx_controller_rx_error_reg ( .D(n217), .CK(clk), .RN(rst_n), 
        .SN(1'b1), .Q(rx_error) );
  DFFS_X1 u_rx_u_rx_controller_rx_valid_reg ( .D(n205), .CK(clk), .SN(rst_n), 
        .QN(rx_valid) );
  DFFR_X2 u_rx_u_rx_controller_state_reg ( .D(n123), .CK(clk), .RN(rst_n), .Q(
        u_rx_u_rx_controller_state), .QN(n206) );
  INV_X2 U144 ( .A(n125), .ZN(n187) );
  CLKBUF_X1 U145 ( .A(rx_link_in[9]), .Z(n124) );
  INV_X1 U146 ( .A(n125), .ZN(n199) );
  XNOR2_X2 U147 ( .A(n182), .B(tx_data_i[4]), .ZN(n195) );
  XOR2_X2 U148 ( .A(tx_data_i[3]), .B(tx_data_i[9]), .Z(n182) );
  XNOR2_X1 U149 ( .A(n149), .B(n148), .ZN(n158) );
  INV_X1 U150 ( .A(rx_link_in[14]), .ZN(n132) );
  OR2_X1 U151 ( .A1(n172), .A2(u_rx_u_rx_controller_state), .ZN(n130) );
  XNOR2_X2 U152 ( .A(n147), .B(rx_link_in[10]), .ZN(n152) );
  XNOR2_X2 U153 ( .A(rx_link_in[6]), .B(rx_link_in[5]), .ZN(n147) );
  NAND2_X1 U154 ( .A1(rx_link_in[4]), .A2(rx_link_in[14]), .ZN(n140) );
  XNOR2_X1 U155 ( .A(n146), .B(n145), .ZN(n149) );
  XNOR2_X1 U156 ( .A(n129), .B(rx_link_in[7]), .ZN(n146) );
  XNOR2_X1 U157 ( .A(n152), .B(n151), .ZN(n157) );
  NOR2_X1 U158 ( .A1(rx_link_in[6]), .A2(n141), .ZN(n142) );
  NOR2_X1 U159 ( .A1(n140), .A2(n139), .ZN(n143) );
  XNOR2_X1 U160 ( .A(n152), .B(n135), .ZN(n167) );
  NOR2_X4 U161 ( .A1(u_tx_u_tx_ctrl_state[0]), .A2(n173), .ZN(n125) );
  XOR2_X1 U162 ( .A(rx_link_in[11]), .B(rx_link_in[2]), .Z(n126) );
  NOR2_X2 U163 ( .A1(n212), .A2(u_tx_u_tx_ctrl_state[1]), .ZN(n202) );
  XNOR2_X2 U164 ( .A(n127), .B(n126), .ZN(n160) );
  XNOR2_X2 U165 ( .A(n133), .B(n132), .ZN(n127) );
  XNOR2_X1 U166 ( .A(n128), .B(n196), .ZN(n197) );
  XNOR2_X1 U167 ( .A(n195), .B(tx_data_i[2]), .ZN(n128) );
  XNOR2_X2 U168 ( .A(rx_link_in[6]), .B(rx_link_in[9]), .ZN(n133) );
  INV_X1 U169 ( .A(rx_link_in[9]), .ZN(n129) );
  NAND3_X1 U170 ( .A1(n170), .A2(n165), .A3(n164), .ZN(n205) );
  NOR3_X1 U171 ( .A1(n169), .A2(n159), .A3(n130), .ZN(n123) );
  NAND2_X1 U172 ( .A1(n171), .A2(n170), .ZN(n217) );
  INV_X1 U173 ( .A(n168), .ZN(n163) );
  AND2_X1 U174 ( .A1(n166), .A2(n144), .ZN(n165) );
  AND2_X1 U175 ( .A1(n137), .A2(rx_link_in[12]), .ZN(n131) );
  CLKBUF_X1 U176 ( .A(n147), .Z(n148) );
  INV_X1 U177 ( .A(n167), .ZN(n162) );
  NAND2_X1 U178 ( .A1(n163), .A2(n162), .ZN(n164) );
  INV_X1 U179 ( .A(n202), .ZN(n218) );
  XNOR2_X1 U181 ( .A(rx_link_in[7]), .B(rx_link_in[8]), .ZN(n134) );
  XNOR2_X1 U182 ( .A(n134), .B(rx_link_in[13]), .ZN(n161) );
  NAND2_X1 U183 ( .A1(n160), .A2(n161), .ZN(n136) );
  XNOR2_X1 U184 ( .A(rx_link_in[12]), .B(rx_link_in[1]), .ZN(n135) );
  NAND2_X1 U185 ( .A1(n136), .A2(n167), .ZN(n166) );
  AND3_X1 U186 ( .A1(rx_link_in[11]), .A2(rx_link_in[13]), .A3(rx_link_in[10]), 
        .ZN(n137) );
  INV_X1 U187 ( .A(rx_link_in[8]), .ZN(n138) );
  NAND2_X1 U188 ( .A1(n138), .A2(rx_link_in[5]), .ZN(n139) );
  NAND2_X1 U189 ( .A1(rx_link_in[7]), .A2(n124), .ZN(n141) );
  NAND3_X1 U190 ( .A1(n131), .A2(n143), .A3(n142), .ZN(n172) );
  NAND2_X1 U191 ( .A1(n172), .A2(n206), .ZN(n144) );
  XNOR2_X1 U192 ( .A(rx_link_in[12]), .B(rx_link_in[0]), .ZN(n145) );
  XNOR2_X1 U193 ( .A(rx_link_in[8]), .B(rx_link_in[3]), .ZN(n150) );
  XNOR2_X1 U194 ( .A(n150), .B(rx_link_in[14]), .ZN(n151) );
  XNOR2_X1 U195 ( .A(rx_link_in[11]), .B(rx_link_in[4]), .ZN(n153) );
  NAND2_X1 U196 ( .A1(n158), .A2(n153), .ZN(n156) );
  INV_X1 U197 ( .A(n153), .ZN(n154) );
  NAND2_X1 U198 ( .A1(n157), .A2(n154), .ZN(n155) );
  OAI211_X1 U199 ( .C1(n158), .C2(n157), .A(n156), .B(n155), .ZN(n159) );
  INV_X1 U200 ( .A(n159), .ZN(n170) );
  NOR2_X1 U201 ( .A1(n161), .A2(n160), .ZN(n168) );
  OAI21_X1 U202 ( .B1(n168), .B2(n167), .A(n166), .ZN(n169) );
  INV_X1 U203 ( .A(n169), .ZN(n171) );
  INV_X1 U204 ( .A(tx_start), .ZN(n173) );
  MUX2_X1 U205 ( .A(tx_data_i[3]), .B(u_tx_u_tx_ctrl_tx_data_reg[3]), .S(n187), 
        .Z(n119) );
  INV_X1 U206 ( .A(tx_data_i[7]), .ZN(n191) );
  XNOR2_X1 U207 ( .A(n191), .B(tx_data_i[5]), .ZN(n194) );
  INV_X1 U208 ( .A(tx_data_i[8]), .ZN(n192) );
  XNOR2_X1 U209 ( .A(n192), .B(tx_data_i[3]), .ZN(n174) );
  XNOR2_X1 U210 ( .A(n194), .B(n174), .ZN(n175) );
  XNOR2_X1 U211 ( .A(tx_data_i[2]), .B(tx_data_i[1]), .ZN(n183) );
  XNOR2_X1 U212 ( .A(n183), .B(tx_data_i[0]), .ZN(n180) );
  XNOR2_X1 U213 ( .A(n175), .B(n180), .ZN(n176) );
  MUX2_X1 U214 ( .A(n176), .B(u_tx_u_tx_ctrl_tx_parity_reg[0]), .S(n187), .Z(
        n111) );
  MUX2_X1 U215 ( .A(rx_data[0]), .B(rx_link_in[4]), .S(
        u_rx_u_rx_controller_state), .Z(n97) );
  MUX2_X1 U216 ( .A(rx_data[1]), .B(rx_link_in[5]), .S(
        u_rx_u_rx_controller_state), .Z(n98) );
  MUX2_X1 U217 ( .A(rx_data[2]), .B(rx_link_in[6]), .S(
        u_rx_u_rx_controller_state), .Z(n99) );
  MUX2_X1 U218 ( .A(rx_data[3]), .B(rx_link_in[7]), .S(
        u_rx_u_rx_controller_state), .Z(n100) );
  MUX2_X1 U219 ( .A(rx_data[4]), .B(rx_link_in[8]), .S(
        u_rx_u_rx_controller_state), .Z(n101) );
  MUX2_X1 U220 ( .A(rx_data[5]), .B(n124), .S(u_rx_u_rx_controller_state), .Z(
        n102) );
  MUX2_X1 U221 ( .A(rx_data[6]), .B(rx_link_in[10]), .S(
        u_rx_u_rx_controller_state), .Z(n103) );
  MUX2_X1 U222 ( .A(rx_data[7]), .B(rx_link_in[11]), .S(
        u_rx_u_rx_controller_state), .Z(n104) );
  MUX2_X1 U223 ( .A(rx_data[8]), .B(rx_link_in[12]), .S(
        u_rx_u_rx_controller_state), .Z(n105) );
  MUX2_X1 U224 ( .A(rx_data[9]), .B(rx_link_in[13]), .S(
        u_rx_u_rx_controller_state), .Z(n106) );
  MUX2_X1 U225 ( .A(rx_data[10]), .B(rx_link_in[14]), .S(
        u_rx_u_rx_controller_state), .Z(n107) );
  XNOR2_X1 U226 ( .A(tx_data_i[10]), .B(tx_data_i[6]), .ZN(n178) );
  XNOR2_X1 U227 ( .A(tx_data_i[4]), .B(tx_data_i[7]), .ZN(n177) );
  XNOR2_X1 U228 ( .A(n178), .B(n177), .ZN(n179) );
  XNOR2_X1 U229 ( .A(n180), .B(n179), .ZN(n181) );
  MUX2_X1 U230 ( .A(n181), .B(u_tx_u_tx_ctrl_tx_parity_reg[3]), .S(n187), .Z(
        n108) );
  OAI21_X1 U231 ( .B1(n218), .B2(n215), .A(n187), .ZN(u_tx_u_tx_ctrl_N43) );
  XNOR2_X1 U232 ( .A(n192), .B(tx_data_i[6]), .ZN(n184) );
  XNOR2_X1 U233 ( .A(n184), .B(n183), .ZN(n185) );
  XNOR2_X1 U234 ( .A(n195), .B(n185), .ZN(n186) );
  MUX2_X1 U235 ( .A(n186), .B(u_tx_u_tx_ctrl_tx_parity_reg[1]), .S(n187), .Z(
        n110) );
  OAI21_X1 U236 ( .B1(n218), .B2(n216), .A(n187), .ZN(u_tx_u_tx_ctrl_N41) );
  MUX2_X1 U237 ( .A(tx_data_i[0]), .B(u_tx_u_tx_ctrl_tx_data_reg[0]), .S(n187), 
        .Z(n122) );
  MUX2_X1 U238 ( .A(tx_data_i[1]), .B(u_tx_u_tx_ctrl_tx_data_reg[1]), .S(n199), 
        .Z(n121) );
  OAI22_X1 U239 ( .A1(n199), .A2(tx_data_i[2]), .B1(
        u_tx_u_tx_ctrl_tx_data_reg[2]), .B2(n125), .ZN(n188) );
  INV_X1 U240 ( .A(n188), .ZN(n120) );
  OAI22_X1 U241 ( .A1(n199), .A2(tx_data_i[4]), .B1(
        u_tx_u_tx_ctrl_tx_data_reg[4]), .B2(n125), .ZN(n189) );
  INV_X1 U242 ( .A(n189), .ZN(n118) );
  MUX2_X1 U243 ( .A(tx_data_i[5]), .B(u_tx_u_tx_ctrl_tx_data_reg[5]), .S(n199), 
        .Z(n117) );
  NAND2_X1 U244 ( .A1(n125), .A2(tx_data_i[6]), .ZN(n190) );
  OAI21_X1 U245 ( .B1(n125), .B2(n211), .A(n190), .ZN(n116) );
  AOI22_X1 U246 ( .A1(n125), .A2(n191), .B1(n209), .B2(n187), .ZN(n115) );
  AOI22_X1 U247 ( .A1(n125), .A2(n192), .B1(n208), .B2(n187), .ZN(n114) );
  MUX2_X1 U248 ( .A(tx_data_i[9]), .B(u_tx_u_tx_ctrl_tx_data_reg[9]), .S(n199), 
        .Z(n113) );
  INV_X1 U249 ( .A(tx_data_i[10]), .ZN(n193) );
  AOI22_X1 U250 ( .A1(n125), .A2(n193), .B1(n207), .B2(n187), .ZN(n112) );
  XNOR2_X1 U251 ( .A(n194), .B(n193), .ZN(n196) );
  AOI22_X1 U252 ( .A1(n125), .A2(n197), .B1(n210), .B2(n187), .ZN(n109) );
  NAND2_X1 U253 ( .A1(n187), .A2(n218), .ZN(u_tx_u_tx_ctrl_N55) );
  OAI21_X1 U254 ( .B1(n207), .B2(n218), .A(n199), .ZN(u_tx_u_tx_ctrl_N54) );
  AOI21_X1 U255 ( .B1(u_tx_u_tx_ctrl_tx_data_reg[9]), .B2(n202), .A(n125), 
        .ZN(n198) );
  INV_X1 U256 ( .A(n198), .ZN(u_tx_u_tx_ctrl_N53) );
  OAI21_X1 U257 ( .B1(n208), .B2(n218), .A(n199), .ZN(u_tx_u_tx_ctrl_N52) );
  OAI21_X1 U258 ( .B1(n209), .B2(n218), .A(n187), .ZN(u_tx_u_tx_ctrl_N51) );
  OAI21_X1 U259 ( .B1(n211), .B2(n218), .A(n199), .ZN(u_tx_u_tx_ctrl_N50) );
  AOI21_X1 U260 ( .B1(u_tx_u_tx_ctrl_tx_data_reg[5]), .B2(n202), .A(n125), 
        .ZN(n200) );
  INV_X1 U261 ( .A(n200), .ZN(u_tx_u_tx_ctrl_N49) );
  AND2_X1 U262 ( .A1(u_tx_u_tx_ctrl_tx_data_reg[4]), .A2(n202), .ZN(
        u_tx_u_tx_ctrl_N48) );
  OAI21_X1 U263 ( .B1(n214), .B2(n218), .A(n187), .ZN(u_tx_u_tx_ctrl_N47) );
  AND2_X1 U264 ( .A1(u_tx_u_tx_ctrl_tx_data_reg[2]), .A2(n202), .ZN(
        u_tx_u_tx_ctrl_N46) );
  AOI21_X1 U265 ( .B1(u_tx_u_tx_ctrl_tx_data_reg[1]), .B2(n202), .A(n125), 
        .ZN(n201) );
  INV_X1 U266 ( .A(n201), .ZN(u_tx_u_tx_ctrl_N45) );
  AOI21_X1 U267 ( .B1(u_tx_u_tx_ctrl_tx_data_reg[0]), .B2(n202), .A(n125), 
        .ZN(n203) );
  INV_X1 U268 ( .A(n203), .ZN(u_tx_u_tx_ctrl_N44) );
  OAI21_X1 U269 ( .B1(n210), .B2(n218), .A(n187), .ZN(u_tx_u_tx_ctrl_N42) );
  NOR2_X1 U270 ( .A1(n213), .A2(n218), .ZN(u_tx_u_tx_ctrl_N40) );
endmodule

