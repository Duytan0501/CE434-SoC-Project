editDelete -type Special -use POWER
### pg connection for sram ###

globalNetConnect VDD -type pgpin -pin VDDARRAY  -inst * -override
globalNetConnect VDD -type pgpin -pin VDDARRAY! -inst * -override
globalNetConnect VDD -type pgpin -pin VDD!      -inst * -override
globalNetConnect VSS -type pgpin -pin VSS!      -inst * -override
# refer for IOPAD pg connection /ictc/teacher_data/ictc_thenguyen/croc/openroad/scripts/power_connect.tcl
deselectAll
selectInst i_croc_soc/i_croc/gen_sram_bank_1__i_sram/gen_512x32xBx1_i_cut
set box_1 [dbShape -output rect [dbget selected.box ] SIZE 10]
createRouteBlk -name sram_rblk -layer Metal5 -box $box_1

deselectAll
selectInst i_croc_soc/i_croc/gen_sram_bank_0__i_sram/gen_512x32xBx1_i_cut
set box_2 [dbShape -output rect [dbget selected.box ] SIZE 10]
createRouteBlk -name sram_rblk -layer Metal5 -box $box_2

sroute -connect { blockPin corePin floatingStripe } -layerChangeRange { Metal1 Metal2 } -blockPinTarget { nearestRingStripe nearestTarget } -corePinTarget { firstAfterRowEnd } -floatingStripeTarget { blockring padring ring stripe ringpin blockpin followpin } -allowJogging 1 -crossoverViaLayerRange { Metal1 Metal2 } -nets {VDD VSS} -allowLayerChange 1 -blockPin useLef -targetViaLayerRange { Metal1 Metal2 }

set start_vertical [dbget top.fPlan.corebox_llx]
set start_horizontal [dbget top.fPlan.corebox_lly]

setAddStripeMode -reset
setAddStripeMode -stacked_via_top_layer Metal3 -stacked_via_bottom_layer Metal1 -stapling_nets_style side_to_side
addstripe -layer Metal3 -direction vertical -nets {VDD VSS} -width 1 -set_to_set_distance 15 -spacing 4 -start $start_vertical

setAddStripeMode -reset
setAddStripeMode -stacked_via_top_layer Metal4 -stacked_via_bottom_layer Metal3 -stapling_nets_style side_to_side
addstripe -layer Metal4 -direction horizontal -nets {VDD VSS} -width 1 -set_to_set_distance 30 -spacing 8 -start $start_horizontal

setAddStripeMode -stacked_via_top_layer Metal5 -stacked_via_bottom_layer Metal4 -stapling_nets_style side_to_side
addstripe -layer Metal5 -direction vertical   -nets {VDD VSS} -width 1 -set_to_set_distance 15 -spacing 4 -start $start_vertical
# editDelete -type Special -use POWER -layer {TopMetal1 TopMetal2}
setAddStripeMode -stacked_via_top_layer TopMetal1 -stacked_via_bottom_layer Metal5 -stapling_nets_style side_to_side
addstripe -layer TopMetal1 -direction horizontal -nets {VDD VSS} -width 4 -set_to_set_distance 30 -spacing 8 -start $start_horizontal

setAddStripeMode -stacked_via_top_layer TopMetal2 -stacked_via_bottom_layer TopMetal1 -stapling_nets_style side_to_side
addstripe -layer TopMetal2 -direction vertical   -nets {VDD VSS} -width 4 -set_to_set_distance 30 -spacing 8 -start $start_vertical

#deleteRouteBlk for sram
deleteRouteBlk -name sram_rblk
#editPowerVia -nets VDD -add_vias true -top_layer TopMetal1 -area {609.6 191.94 1412.16 464.52} -uda -orthogonal_only
#editPowerVia -nets VSS -add_vias true -top_layer TopMetal1 -area {609.6 191.94 1412.16 464.52} -uda -orthogonal_only
set cmd "editPowerVia -nets VDD -add_vias true -top_layer TopMetal1 -area  $box -uda -orthogonal_only"
eval $cmd
set cmd "editPowerVia -nets VSS -add_vias true -top_layer TopMetal1 -area  $box -uda -orthogonal_only"
eval $cmd

###
#verifyPowerVia