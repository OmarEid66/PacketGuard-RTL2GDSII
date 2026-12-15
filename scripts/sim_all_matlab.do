#===============================================================================
# Script      : sim_all_matlab.do
# Project     : PacketGuard-RTL2GDSII
# Description : QuestaSim DO script to compile all Verilog-2001 RTL and
#               SystemVerilog testbenches and run automated MATLAB vector
#               co-verification across TX, RX, and Top-Level modules.
#               Run from the repository root: vsim -c -do scripts/sim_all_matlab.do
#===============================================================================

onerror {quit -f -code 1}

if {[file exists work]} {
    vdel -all -lib work
}
vlib work

# Compile Verilog-2001 RTL modules
vlog -lint \
    rtl/tx/tx_parity_gen.v \
    rtl/tx/tx_ctrl.v \
    rtl/tx/tx.v \
    rtl/RX/parity_calc.v \
    rtl/RX/RX_controller.v \
    rtl/RX/RX.v \
    rtl/top/transceiver_top.v

# Compile SystemVerilog testbenches
vlog -sv -lint \
    verification/tx/tx_tb.sv \
    verification/rx/tb.sv \
    verification/top/top_tb.sv

# Run TX testbench (includes Test 9 against matlab/vectors/tx_vectors.hex)
vsim -onfinish stop -voptargs="+acc" +VEC_FILE=matlab/vectors/tx_vectors.hex work.tx_tb
run -all

# Run RX testbench (includes automated check against matlab/vectors/rx_vectors.hex)
vsim -onfinish stop -voptargs="+acc" +VEC_FILE=matlab/vectors/rx_vectors.hex work.tb_rx
run -all

# Run Top-Level testbench (includes Test 9 against matlab/vectors/system_vectors.hex)
vsim -onfinish stop -voptargs="+acc" +VEC_FILE=matlab/vectors/system_vectors.hex work.top_tb
run -all

quit -f -code 0
