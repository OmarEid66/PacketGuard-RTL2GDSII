
puts "========== PACKETGUARD SIGNOFF CHECKS =========="
set FINAL $PROJECT_ROOT/physical_design/outputs/final
file mkdir $REPORTS/final
puts "\n========== 1. ROUTING DRC =========="
if {[catch {redirect -file $REPORTS/final/icc_routing_drc.rpt {
    verify_zrt_route
}} err]} {
    puts "ROUTING DRC ERROR: $err"
} else {
    puts "Routing DRC verification completed."
}
puts "\n========== 2. FINAL TIMING =========="
if {[catch {redirect -file $REPORTS/final/final_timing.rpt {
    report_timing
}} err]} {
    puts "TIMING ERROR: $err"
} else {
    puts "Final timing report generated."
}
puts "\n========== 3. DESIGN AREA =========="
if {[catch {redirect -file $REPORTS/final/final_area.rpt {
    report_design
}} err]} {
    puts "AREA REPORT ERROR: $err"
} else {
    puts "Area report generated."
}
puts "\n========== 4. CLOCK TREE =========="
if {[catch {redirect -file $REPORTS/final/final_clock_tree.rpt {
    report_clock_tree
}} err]} {
    puts "CLOCK REPORT ERROR: $err"
} else {
    puts "Clock tree report generated."
}
puts "\n========== 5. SAVE FINAL DESIGN =========="
if {[catch {save_mw_cel -design $TOP} err]} {
    puts "SAVE ERROR: $err"
} else {
    puts "Final Milkyway design saved."
}
puts "\n========== 6. CHECK GDS AND NETLIST =========="
foreach p [list     "$FINAL/transceiver_top.gds"     "$NETLIST"     "$SDC"] {
    if {[file exists $p]} {
        puts "FOUND: $p"
    } else {
        puts "MISSING: $p"
    }
}
puts "\n========== 7. SEARCH DRC/LVS RULE DECKS =========="
if {[catch {
    set rules [exec find $PDK $PROJECT_ROOT/physical_design         -type f \( -iname "*.svrf" -o -iname "*.rule"         -o -iname "*drc*" -o -iname "*lvs*" \)]
    puts $rules
} err]} {
    puts "RULE DECK SEARCH: $err"
}
puts "\nReports directory: $REPORTS/final"
puts "========== SIGNOFF CHECKS COMPLETE =========="

