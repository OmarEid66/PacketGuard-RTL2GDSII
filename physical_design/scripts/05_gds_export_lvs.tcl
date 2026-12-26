
source /home/ahesham/PacketGuard-RTL2GDSII/PacketGuard-RTL2GDSII/physical_design/scripts/00_common_setup.tcl
puts "========== PACKETGUARD GDS EXPORT =========="
set_write_stream_options -reset
set_write_stream_options     -map_layer $PDK/tech/strmout/FreePDK45_10m_gdsout.map     -child_depth 20     -output_pin {geometry text}     
file mkdir $OUT/final
write_stream     -lib_name $MW_LIB     -format gds     -cells $TOP     $OUT/final/transceiver_top_lvs.gds
puts "========== GDS EXPORT COMPLETE =========="

