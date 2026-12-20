##############################
# Setup
##############################

set ROOT /home/s23521402/FNPJ
set STAGE 11_static_power

cd $ROOT

set RPT_DIR $ROOT/rpt/voltus/$STAGE
set OUT_DIR $ROOT/output/voltus/$STAGE

file mkdir $RPT_DIR
file mkdir $OUT_DIR

##############################
# Power Analysis Configuration
##############################

set_power_analysis_mode -reset

set_power_analysis_mode \
    -method static \
    -default_frequency 50 \
    -report_missing_input true \
    -report_library_usage true \
    -create_binary_db true \
    -write_static_currents true \
    -generate_current_for_rail {VDD VSS}

##############################
# Switching Activity
##############################

set_default_switching_activity -reset

set_default_switching_activity \
    -input_activity 0.1 \
    -seq_activity 0.1 \
    -global_activity 0.1 \
    -duty 0.5 \
    -period 20

##############################
# Power Analysis
##############################

report_power \
    -view VIEW_SETUP \
    -format detailed \
    -o $OUT_DIR \
    -outfile ../../../rpt/voltus/${STAGE}/static_power

puts "Stage 11: Static Power Analysis completed."
