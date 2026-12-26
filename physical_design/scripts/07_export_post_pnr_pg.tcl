# ============================================================
# PacketGuard - Post-PNR Export Script
# Tool: Synopsys IC Compiler G-2012.06-ICC-SP2
# Top: transceiver_top
# ============================================================

puts "\n========== PACKETGUARD POST-PNR EXPORT =========="

# ------------------------------------------------------------
# 1. Load project configuration
# ------------------------------------------------------------

source /home/ahesham/PacketGuard-RTL2GDSII/PacketGuard-RTL2GDSII/physical_design/scripts/00_common_setup.tcl

set TOP transceiver_top_pg

set OUT_DIR "$PROJECT_ROOT/physical_design/outputs/final"
set REPORT_DIR "$PROJECT_ROOT/physical_design/reports/final"

file mkdir $OUT_DIR
file mkdir $REPORT_DIR

set LOG "$REPORT_DIR/post_pnr_export.log"

# ------------------------------------------------------------
# 2. Open saved routed Milkyway design
# ------------------------------------------------------------

if {[catch {
    open_mw_lib $MW_LIB
    open_mw_cel $TOP
} err]} {
    puts "ERROR opening routed design: $err"
    error "Cannot continue without routed design."
}

puts "Current design: [current_design]"

# ------------------------------------------------------------
# 3. Export DEF
# ------------------------------------------------------------

puts "\n========== EXPORT DEF =========="

if {[catch {
    write_def "$OUT_DIR/${TOP}.def"
} err]} {
    puts "DEF EXPORT FAILED: $err"
} else {
    puts "DEF EXPORT COMPLETED"
}

# ------------------------------------------------------------
# 4. Extract routed parasitics and export SPEF
# ------------------------------------------------------------

puts "\n========== SPEF EXTRACTION =========="

if {[catch {
    extract_rc
    write_parasitics -output "$OUT_DIR/${TOP}.spef"
} err]} {
    puts "SPEF EXPORT FAILED: $err"
} else {
    puts "SPEF EXPORT COMPLETED"
}

# ------------------------------------------------------------
# 5. Export post-PNR Verilog
# ------------------------------------------------------------

puts "\n========== EXPORT POST-PNR VERILOG =========="

if {[catch {
    write_verilog "$OUT_DIR/${TOP}_pnr.v"
} err]} {
    puts "VERILOG EXPORT FAILED: $err"
} else {
    puts "VERILOG EXPORT COMPLETED"
}

# ------------------------------------------------------------
# 6. Export SDC
# ------------------------------------------------------------

puts "\n========== EXPORT SDC =========="

if {[catch {
    write_sdc "$OUT_DIR/${TOP}_pnr.sdc"
} err]} {
    puts "SDC EXPORT FAILED: $err"
} else {
    puts "SDC EXPORT COMPLETED"
}

# ------------------------------------------------------------
# 7. Export SDF
# ------------------------------------------------------------

puts "\n========== EXPORT SDF =========="

if {[catch {
    write_sdf "$OUT_DIR/${TOP}_pnr.sdf"
} err]} {
    puts "SDF EXPORT FAILED: $err"
} else {
    puts "SDF EXPORT COMPLETED"
}

# ------------------------------------------------------------
# 8. Generate post-PNR reports
# ------------------------------------------------------------

puts "\n========== GENERATE REPORTS =========="

if {[catch {
    redirect -file "$REPORT_DIR/post_pnr_timing.rpt" {
        report_timing
    }
} err]} {
    puts "TIMING REPORT FAILED: $err"
}

if {[catch {
    redirect -file "$REPORT_DIR/post_pnr_area.rpt" {
        report_design
    }
} err]} {
    puts "AREA REPORT FAILED: $err"
}

if {[catch {
    redirect -file "$REPORT_DIR/post_pnr_clock_tree.rpt" {
        report_clock_tree
    }
} err]} {
    puts "CLOCK REPORT FAILED: $err"
}

if {[catch {
    redirect -file "$REPORT_DIR/post_pnr_power.rpt" {
        report_power
    }
} err]} {
    puts "POWER REPORT FAILED: $err"
}

# ------------------------------------------------------------
# 9. Check output files
# ------------------------------------------------------------

puts "\n========== EXPORTED FILES =========="

foreach f [list \
    "$OUT_DIR/${TOP}.def" \
    "$OUT_DIR/${TOP}.spef" \
    "$OUT_DIR/${TOP}_pnr.v" \
    "$OUT_DIR/${TOP}_pnr.sdc" \
    "$OUT_DIR/${TOP}_pnr.sdf" \
    "$OUT_DIR/${TOP}.gds" \
    "$REPORT_DIR/post_pnr_timing.rpt" \
    "$REPORT_DIR/post_pnr_area.rpt" \
    "$REPORT_DIR/post_pnr_clock_tree.rpt" \
    "$REPORT_DIR/post_pnr_power.rpt"] {

    if {[file exists $f] && [file size $f] > 0} {
        puts "FOUND: $f ([file size $f] bytes)"
    } else {
        puts "MISSING OR EMPTY: $f"
    }
}

puts "\n========== POST-PNR EXPORT FINISHED =========="
