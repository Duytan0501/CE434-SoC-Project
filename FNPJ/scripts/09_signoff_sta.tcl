# ============================================================
# Stage 09: Signoff Static Timing Analysis
# Tool: Cadence Tempus
# Technology: GPDK45
# ============================================================

set ROOT /home/s23521402/FNPJ
set STAGE 09_signoff_sta

cd $ROOT

set RPT_DIR "$ROOT/rpt/pnr/${STAGE}"
set INPUT_DIR "$ROOT/output/pnr/06_route_opt"

exec mkdir -p $RPT_DIR

# ============================================================
# 1. Load MMMC Configuration
# ============================================================

read_view_definition data/scripts/mmmc.view

# ============================================================
# 2. Load Post-PnR Netlist
# ============================================================

read_verilog ${INPUT_DIR}/top.v

set_top_module top

# ============================================================
# 3. Read Parasitics
# ============================================================

read_spef -rc_corner RC_SLOW \
    ${INPUT_DIR}/top_RC_SLOW.spef

read_spef -rc_corner RC_FAST \
    ${INPUT_DIR}/top_RC_FAST.spef

# ============================================================
# 4. Set Analysis Views
# ============================================================

set_analysis_view \
    -setup {VIEW_SETUP} \
    -hold {VIEW_HOLD}

# ============================================================
# 5. Design Mode
# ============================================================

set_design_mode -process 45

# ============================================================
# 6. Timing Analysis Mode
# ============================================================

set_analysis_mode \
    -analysisType onChipVariation \
    -cppr both \
    -sequentialConstProp true \
    -asyncChecks async

# ============================================================
# 7. Clock Propagation and Constraints
# ============================================================

set_interactive_constraint_modes \
    [all_constraint_modes -active]

set_propagated_clock [all_clocks]

set_max_fanout 32 [current_design]

set_interactive_constraint_modes {}

# ============================================================
# 8. Signal Integrity
# ============================================================

set_delay_cal_mode -siAware true

# ============================================================
# 9. Update Timing
# ============================================================

update_timing -full

# ============================================================
# 10. Check Timing
# ============================================================

check_timing \
    > ${RPT_DIR}/check_timing.rpt

check_timing -verbose \
    > ${RPT_DIR}/check_timing_verbose.rpt

# ============================================================
# 11. Report Clocks and Analysis Views
# ============================================================

report_clocks \
    > ${RPT_DIR}/clocks.rpt

report_analysis_views \
    > ${RPT_DIR}/analysis_views.rpt

# ============================================================
# 12. Parasitic Annotation
# ============================================================

report_annotated_parasitics -view VIEW_SETUP \
    > ${RPT_DIR}/parasitics_setup.rpt

report_annotated_parasitics -view VIEW_HOLD \
    > ${RPT_DIR}/parasitics_hold.rpt

# ============================================================
# 13. Setup Timing Report
# ============================================================

report_timing -late \
    -max_paths 1000 \
    -path_type full_clock \
    > ${RPT_DIR}/setup.rpt

# ============================================================
# 14. Hold Timing Report
# ============================================================

report_timing -early \
    -max_paths 1000 \
    -path_type full_clock \
    > ${RPT_DIR}/hold.rpt

# ============================================================
# 15. Constraint Violations
# ============================================================

report_constraint -all_violators \
    > ${RPT_DIR}/violations.rpt

# ============================================================
# 16. Timing Analysis Coverage
# ============================================================

report_analysis_coverage \
    > ${RPT_DIR}/coverage.rpt

report_analysis_coverage -verbose untested \
    > ${RPT_DIR}/coverage_untested.rpt

# ============================================================
# 17. Final Timing Reports
# ============================================================

report_timing -late \
    -max_paths 1 \
    -path_type full_clock \
    > ${RPT_DIR}/final_setup.rpt

report_timing -early \
    -max_paths 20 \
    -path_type full_clock \
    > ${RPT_DIR}/final_hold.rpt

# ============================================================
# End of Stage 09
# ============================================================

puts "============================================"
puts "Stage 09: Signoff STA completed."
puts "Reports saved to: $RPT_DIR"
puts "============================================"
