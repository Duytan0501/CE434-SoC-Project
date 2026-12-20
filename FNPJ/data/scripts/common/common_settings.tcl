
# set cpu usage
setMultiCpuUsage -localCpu 2

##--- Set user grids
# setPreference ConstraintUserXGrid 0.1
# setPreference ConstraintUserXOffset 0.1
# setPreference ConstraintUserYGrid 0.1
# setPreference ConstraintUserYOffset 0.1
# setPreference SnapAllCorners 1

# Timing global setting
# setAnalysisMode -analysisType onchipvariation

set_interactive_constraint_modes [all_constraint_modes -active]

# set_propagated_clock [all_clocks]

set_max_fanout 32 [current_design]

# set_max_transition 0.5 [current_design]
# setExtractRCMode -layerIndependent 1
# setExtractRCMode -defViaCap true

############################
### Process ###
############################

setDesignMode -reset -congEffort
setDesignMode -flowEffort standard -process 45

setDesignMode -topRoutingLayer Metal6
setDesignMode -bottomRoutingLayer Metal2

# dbset top.terms.net.skipRouting 1

setDesignMode -congEffort high

############################
### setup place ###
############################

#TMP setPlaceMode -place_detail_check_cut_spacing true
#TMP setPlaceMode -place_detail_use_check_drc true
#TMP setPlaceMode -place_detail_check_route true
#TMP setPlaceMode -place_detail_dpt_flow true

setPlaceMode -place_opt_post_place_tcl \
    "$ROOT/data/scripts/common/place_opt_post_place.tcl"

############################
### report timing format ###
############################

source "$ROOT/data/scripts/utility/report_timing_format.tcl"

############################
### set path group ###
############################

reset_path_group -all

set REG [filter_collection [all_registers] \
    "is_integrated_clock_gating_cell != true"]

set SRAM [get_cells u_sram/u_macro]

set REG [remove_from_collection $REG $SRAM]

set MEM_IN [get_pins {
    u_sram/u_macro/CEN
    u_sram/u_macro/WEN
    u_sram/u_macro/A*
    u_sram/u_macro/D*
}]

set MEM_OUT [get_pins {
    u_sram/u_macro/Q*
}]

puts "REG count: [sizeof_collection $REG]"
puts "SRAM count: [sizeof_collection $SRAM]"
puts "SRAM input pins: [sizeof_collection $MEM_IN]"
puts "SRAM output pins: [sizeof_collection $MEM_OUT]"

if {[sizeof_collection $SRAM] != 1 ||
    [sizeof_collection $MEM_IN] != 44 ||
    [sizeof_collection $MEM_OUT] != 32} {
    error "Unexpected SRAM collection"
}

## Basic path group

group_path -name reg2reg -from $REG -to $REG

group_path -name reg2mem -from $REG -to $MEM_IN

group_path -name mem2reg -from $SRAM -to $REG

group_path -name reg2out -from $REG -to [all_outputs]

group_path -name in2reg -from [all_inputs -no_clocks] -to $REG

group_path -name in2out -from [all_inputs -no_clocks] -to [all_outputs]

# No ICG cells in the current design
# reg2icg
# in2icg

# set path group

setPathGroupOptions reg2reg -effortLevel high
setPathGroupOptions reg2mem -effortLevel high
setPathGroupOptions mem2reg -effortLevel high
setPathGroupOptions reg2out -effortLevel low
setPathGroupOptions in2reg  -effortLevel low
setPathGroupOptions in2out  -effortLevel low

reportPathGroupOptions

set_interactive_constraint_modes {}

puts "Common settings completed."

