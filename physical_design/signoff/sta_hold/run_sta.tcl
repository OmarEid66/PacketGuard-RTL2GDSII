set SUB /home/ahesham/PacketGuard-RTL2GDSII/PacketGuard-RTL2GDSII/physical_design/submission_hold
set LIB /home/ahesham/PacketGuard-RTL2GDSII/standard_cell_libraries/standard_cell_libraries/NangateOpenCellLibrary_PDKv1_3_v2010_12/lib/Front_End/Liberty/NLDM

foreach {corner rc} {
    ss0p95v125c max   ss0p95vn40c max   tt1p1v25c max
    ff1p25v0c   min   ff1p25vn40c min
} {
    remove_design -all
    remove_lib -all
    set link_path "* $LIB/NangateOpenCellLibrary_$corner.db"
    read_verilog $SUB/transceiver_top_pg_pnr.v
    current_design transceiver_top
    link_design
    read_sdc $SUB/transceiver_top_pg_pnr.sdc
    set_propagated_clock [all_clocks]
    read_parasitics -format spef $SUB/transceiver_top_pg.spef.$rc
    update_timing

    redirect -file $corner.check.rpt {check_timing -verbose; report_annotated_parasitics -check; report_analysis_coverage}
    redirect -file $corner.setup.rpt {report_timing -delay_type max -max_paths 20}
    redirect -file $corner.hold.rpt  {report_timing -delay_type min -max_paths 20}
    redirect -file $corner.viol.rpt  {report_constraint -all_violators}
    echo "===== $corner ====="
    report_global_timing
}
exit
