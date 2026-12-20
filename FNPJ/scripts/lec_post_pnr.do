// ============================================================
// FNPJ - POST-PNR LOGIC EQUIVALENCE CHECK
// Design     : RISC-V SoC
// Technology : GPDK45
// Tool       : Cadence Conformal LEC
// ============================================================

// 1. Setup
set system mode setup
set log file log/lec/lec_post_pnr.log -replace

// 2. Black-box SRAM Hard Macro
add notranslate module sram_2k_macro -library -both

// 3. Read Liberty libraries
read library input_data/lib/slow_vdd1v0_basiccells.lib input_data/lib/sram_2k_macro.lib -liberty -both

// 4. Read Golden Design (Post-Synthesis)
read design output/synthesis/soc_netlist.v -verilog -root top -golden

// 5. Read Revised Design (Post-PnR)
read design output/pnr/06_route_opt/top.v -verilog -root top -revised

// 6. Report Black Box
report black box -detail

// 7. Switch to LEC Mode
set system mode lec

// 8. Compare
add compared points -all
compare

// 9. Generate Reports
report compare data > rpt/lec/post_pnr_compare_data.rpt
report unmapped points > rpt/lec/post_pnr_unmapped_points.rpt
report verification > rpt/lec/post_pnr_verification.rpt
