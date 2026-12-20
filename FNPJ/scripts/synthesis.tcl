
# ============================================================
# FNPJ - BASELINE SYNTHESIS
# Design     : RISC-V SoC
# Technology : GPDK45
# Clock      : 50 MHz
# Tool       : Cadence Genus
# ============================================================

# 1. Synthesis effort
set_db syn_generic_effort medium
set_db syn_map_effort medium
set_db syn_opt_effort medium

# 2. Generic Synthesis
syn_generic

# 3. Technology Mapping
syn_map

# 4. Synthesis Optimization
syn_opt

# 5. Post-Synthesis Audit
check_design -all \
    > "$RPT_DIR/audit/post_syn_design_lint.rpt"

check_design -unresolved \
    > "$RPT_DIR/audit/post_syn_unresolved.rpt"

# 6. Generate Reports
report_qor \
    > "$RPT_DIR/baseline_qor.rpt"

report_timing \
    > "$RPT_DIR/baseline_timing.rpt"

report_area \
    > "$RPT_DIR/baseline_area.rpt"

report_power \
    > "$RPT_DIR/baseline_power.rpt"

report_hierarchy \
    > "$RPT_DIR/baseline_hierarchy.rpt"

# 7. Check SRAM Hard Macro
puts "========== SRAM HARD MACRO =========="
puts [get_db lib_cells *sram_2k_macro*]
puts [get_db insts *u_macro*]

# 8. Export Netlist and SDC
write_hdl > "$OUT_DIR/soc_netlist.v"
write_sdc > "$OUT_DIR/soc_synth.sdc"

puts "========================================"
puts " BASELINE SYNTHESIS COMPLETED"
puts "========================================"

# Save Post-Synthesis Database
file mkdir "$ROOT/work_syn/DBS"
write_db -design $TOP "$ROOT/work_syn/DBS/post_syn.db"
