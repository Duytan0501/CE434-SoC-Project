
# ============================================================
# FNPJ - PRE-SYNTHESIS
# Tool       : Cadence Genus
# Design     : RISC-V SoC
# Technology : GPDK45
# ============================================================

# ------------------------------------------------------------
# 1. Project paths
# ------------------------------------------------------------

set TOP top

set ROOT [file normalize [file join \
    [file dirname [info script]] ..]]

set RTL_DIR "$ROOT/input_data/rtl"
set LIB_DIR "$ROOT/input_data/lib"
set SDC_DIR "$ROOT/input_data/sdc"

set RPT_DIR "$ROOT/rpt/synthesis"
set OUT_DIR "$ROOT/output/synthesis"

file mkdir "$RPT_DIR/audit"
file mkdir $OUT_DIR

cd $ROOT

# ------------------------------------------------------------
# 2. Search paths
# ------------------------------------------------------------

set_db init_lib_search_path $LIB_DIR
set_db init_hdl_search_path $RTL_DIR

# ------------------------------------------------------------
# 3. Read Liberty libraries
# ------------------------------------------------------------

read_libs [list \
    "$LIB_DIR/slow_vdd1v0_basiccells.lib" \
    "$LIB_DIR/sram_2k_macro.lib" \
]

# ------------------------------------------------------------
# 4. Read RTL
# ------------------------------------------------------------

read_hdl -define SYNTHESIS=1 \
    -f "$RTL_DIR/rtl.f"

# ------------------------------------------------------------
# 5. Elaborate design
# ------------------------------------------------------------

elaborate $TOP

# ------------------------------------------------------------
# 6. Pre-Synthesis Audit
# ------------------------------------------------------------

check_design -unresolved \
    > "$RPT_DIR/audit/pre_syn_unresolved.rpt"

check_design -all \
    > "$RPT_DIR/audit/pre_syn_design_lint.rpt"

# ------------------------------------------------------------
# 7. Read timing constraints
# ------------------------------------------------------------

read_sdc "$SDC_DIR/clock.sdc"

check_timing_intent -verbose \
    > "$RPT_DIR/audit/pre_syn_timing_intent.rpt"

# ------------------------------------------------------------
# 8. Report hierarchy
# ------------------------------------------------------------

report_hierarchy \
    > "$RPT_DIR/audit/pre_syn_hierarchy.rpt"
	
	
# SRAM Hard Macro Audit

puts "========== SRAM LIBRARY =========="

puts [get_db lib_cells *sram_2k_macro*]

puts "========== SRAM INSTANCE ========="

puts [get_db insts *u_macro*]	

puts "========================================"
puts " PRE-SYNTHESIS AUDIT COMPLETED"
puts " Review audit reports before synthesis."
puts "========================================"

# Save pre-synthesis database
file mkdir "$ROOT/work_syn/DBS"
write_db -design $TOP "$ROOT/work_syn/DBS/pre_syn.db"
