##############################
# FNPJ - Power Planning
##############################

##############################
# Core Ring
##############################

addRing \
    -nets {VDD VSS} \
    -type core_rings \
    -follow core \
    -layer {
        top    Metal5
        bottom Metal5
        left   Metal6
        right  Metal6
    } \
    -width 2 \
    -spacing 1 \
    -offset 2

##############################
# Vertical Stripes
##############################

setAddStripeMode -reset

setAddStripeMode \
    -stacked_via_bottom_layer Metal4 \
    -stacked_via_top_layer Metal6

addStripe \
    -nets {VDD VSS} \
    -layer Metal6 \
    -direction vertical \
    -width 1 \
    -spacing 2 \
    -set_to_set_distance 20 \
    -start_offset 8

##############################
# Horizontal Stripes
##############################

setAddStripeMode -reset

setAddStripeMode \
    -stacked_via_bottom_layer Metal4 \
    -stacked_via_top_layer Metal6

addStripe \
    -nets {VDD VSS} \
    -layer Metal5 \
    -direction horizontal \
    -width 1 \
    -spacing 2 \
    -set_to_set_distance 20 \
    -start_offset 8

##############################
# Special Route
##############################

sroute \
    -connect {blockPin corePin} \
    -nets {VDD VSS} \
    -blockPin useLef \
    -blockPinTarget {nearestTarget} \
    -corePinTarget {firstAfterRowEnd} \
    -allowJogging 1 \
    -allowLayerChange 1 \
    -layerChangeRange {Metal1 Metal6} \
    -crossoverViaLayerRange {Metal1 Metal6} \
    -targetViaLayerRange {Metal1 Metal6}

puts "Power Planning completed."
