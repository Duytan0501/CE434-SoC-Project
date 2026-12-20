
############################
### Cell Configuration
############################

set TIE_CELL          "TIEHI TIELO"
set TIE_DISTANCE      50
set TIE_FANOUT        10
set DIO_CELL          "ANTENNA"
set FILLER_CELL       "FILL64 FILL32 FILL16 FILL8 FILL4 FILL2 FILL1"

set setupTargetSlack  "0.02"
set holdTargetSlack   "0"
set holdfixCell       ""

############################
### Clock Tree Options
############################

set ccopt_effort low

set clock_layer_trunk_top 5
set clock_layer_trunk_bottom 4
set clock_layer_leaf_top 4
set clock_layer_leaf_bottom 2

set clock_ndr_trunk trunk_ndr
set clock_ndr_leaf leaf_ndr

set cts_target_skew 0.15
set cts_target_trans 0.4
set cts_target_fanout 32
set cts_target_cap 0.2

set cts_use_inverter true
set cts_priority insertion_delay

# Configure clock cells at Stage 03
set skew_buffer ""
set skew_inverter ""

############################
### Optimization Options
############################

set reclaim_area true
set power_effort none

set useful_skew false
set usefulSkewPreCTS false
set usefulSkewCCOPT none

set hold_opt 1
set fix_hold true

############################
### Routing Options
############################

set ant_cell ""
set maxLength 150

set max_route_layer 6
set min_route_layer 2

