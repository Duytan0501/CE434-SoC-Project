##############################
# Setup
##############################

set ROOT /home/s23521402/FNPJ
set STAGE 10_init_voltus

cd $ROOT

set DBS_DIR $ROOT/work_pnr/DBS
set INPUT_DIR $ROOT/output/pnr/06_route_opt

##############################
# Read Design
##############################

read_design -physical_data \
    $DBS_DIR/07_add_filler.invs.dat top

##############################
# Read Parasitics
##############################

read_spef -rc_corner RC_SLOW \
    $INPUT_DIR/top_RC_SLOW.spef

read_spef -rc_corner RC_FAST \
    $INPUT_DIR/top_RC_FAST.spef

##############################
# Check Design
##############################

report_clocks
report_analysis_views

puts "Stage 10: Voltus initialization completed."
