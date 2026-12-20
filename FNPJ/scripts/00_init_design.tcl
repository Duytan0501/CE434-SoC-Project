##############################
# Setup
##############################

set ROOT /home/s23521402/FNPJ
set STAGE 00_init_design
set DBS_DIR "$ROOT/work_pnr/DBS"
set RPT_DIR "$ROOT/rpt/pnr/$STAGE"

cd $ROOT

setMultiCpuUsage -localCpu 2

##############################
# Initialize Design
##############################

source "$ROOT/input_data/lef/all_lef_file.tcl"

set init_verilog "$ROOT/output/synthesis/soc_netlist.v"
set init_design_uniquify 1
set init_design_settop 1
set init_top_cell top
set init_lef_file $init_lef_files
set init_mmmc_file "$ROOT/data/scripts/mmmc.view"
set init_pwr_net {VDD}
set init_gnd_net {VSS}

init_design
setDesignMode -process 45

puts "Done init design."
puts "REQUEST: Target utilization is 58%!"

saveDesign "$DBS_DIR/${STAGE}_init.invs"

##############################
# Check Library
##############################

check_library -all_lib_cell -place \
    > "$RPT_DIR/check_library.rpt"

##############################
# Update Name
##############################

source "$ROOT/data/scripts/common/update_names_format.tcl"
puts "Ports after updating names:"
puts [dbGet top.terms.name]

check_timing -verbose \
    > "$RPT_DIR/check_timing_after_rename.rpt"

##############################
# Change Die/Core Size
##############################

floorPlan -site CoreSite \
    -s 296 297.54 10 10 10 10

##############################
# Create Row
##############################

deleteRow -all
initCoreRow

##############################
# Create Track
##############################

add_tracks -honor_pitch

##############################
# Report Utilization
##############################

checkFPlan -reportUtil \
    > "$RPT_DIR/check_util_before_macro.rpt"

##############################
# Place Hard Macro
##############################

set macro_ptr [dbGet top.insts.cell.name sram_2k_macro -p2]

if {$macro_ptr eq "0x0" || [llength $macro_ptr] != 1} {
    error "Expected exactly one SRAM macro"
}

set macro_name [dbGet $macro_ptr.name]

dbSet $macro_ptr.pHaloTop 10
dbSet $macro_ptr.pHaloBot 10
dbSet $macro_ptr.pHaloLeft 10
dbSet $macro_ptr.pHaloRight 10

placeInstance $macro_name -fixed {30 30}

cutRow

##############################
# IO Pin Placement
##############################

set input_pins {clk reset uart_rx}
set output_pins {uart_tx}

foreach pin [dbGet top.terms.name] {
    if {[string match "gpio_in*" $pin]} {
        lappend input_pins $pin
    }

    if {[string match "gpio_out*" $pin] ||
        [string match "gpio_oe*" $pin]} {
        lappend output_pins $pin
    }
}

if {[llength $input_pins] != 11 ||
    [llength $output_pins] != 17} {
    error "Unexpected IO pin count"
}

editPin -pin $input_pins \
    -side Left \
    -layer Metal3 \
    -spreadType SIDE \
    -fixOverlap 1

editPin -pin $output_pins \
    -side Right \
    -layer Metal3 \
    -spreadType SIDE \
    -fixOverlap 1

##############################
# Check Design
##############################

checkFPlan -reportUtil \
    > "$RPT_DIR/check_util.rpt"

checkDesign -all \
    > "$RPT_DIR/check_design.rpt"

##############################
# Global Connect
##############################

clearGlobalNets

globalNetConnect VDD \
    -type pgpin -pin VDD -inst * -override

globalNetConnect VSS \
    -type pgpin -pin VSS -inst * -override

saveDesign "$DBS_DIR/${STAGE}_floorplan.invs"

##############################
# Add Endcap
##############################

# Skipped: No dedicated endcap cell confirmed.

##############################
# Add PG
##############################

source "$ROOT/data/scripts/PG/create_pg.tcl"

##############################
# Verify Power
##############################

verify_power_via \
    > "$RPT_DIR/verify_power_via.rpt"

verify_connectivity -net {VDD VSS} -type special \
    > "$RPT_DIR/verify_pg_connectivity.rpt"

verify_drc \
    > "$RPT_DIR/verify_drc.rpt"

checkDesign -powerGround \
    > "$RPT_DIR/check_power_ground.rpt"

saveDesign "$DBS_DIR/${STAGE}_PG.invs"

##############################
# Add Well Tap
##############################

# Skipped: No dedicated well tap cell confirmed.

##############################
# Save Design
##############################

saveDesign "$DBS_DIR/${STAGE}.invs"

##############################
# Timing Report Format
##############################

source "$ROOT/data/scripts/utility/report_timing_format.tcl"

##############################
# Pre-Place Timing
##############################

timeDesign -prePlace \
    -pathReports \
    -slackReports \
    -numPaths 1000 \
    -prefix ${STAGE}_prePlace \
    -outDir $RPT_DIR

puts "Stage 00 completed."
