
##############################
# Setup
##############################
set ROOT /home/s23521402/FNPJ
set STAGE 06_route_opt

cd $ROOT

# limitations under the License.
set central_path data

source ${central_path}/scripts/common/common_settings.tcl
source ${central_path}/scripts/common/user_settings.tcl
source ${central_path}/scripts/common/config.tcl

exec mkdir -p ./rpt/pnr/${STAGE}

##############################


##############
# Routing
##############
setNanoRouteMode -reset

# setNanoRouteMode -dbProcessNode 45
setNanoRouteMode -quiet -routeInsertAntennaDiode 1
setNanoRouteMode -quiet -routeAntennaCellName ANTENNA
setNanoRouteMode -quiet -timingEngine {}
setNanoRouteMode -quiet -routeWithTimingDriven 1
setNanoRouteMode -quiet -routeWithSiDriven 1
setNanoRouteMode -quiet -routeWithSiPostRouteFix 0

# setNanoRouteMode -quiet -drouteStartIteration default
# setNanoRouteMode -quiet -routeBottomRoutingLayer default

setNanoRouteMode -quiet -drouteEndIteration default
setNanoRouteMode -quiet -routeWithTimingDriven true
setNanoRouteMode -quiet -routeWithSiDriven true
setNanoRouteMode -quiet -routeExpAdvancedPinAccess 2
setNanoRouteMode -drouteUseMultiCutViaEffort default


##############################
# Post-route Setup Optimization
##############################
setOptMode -addInstancePrefix fnpj_postRoute_setup_
optDesign -postRoute


saveDesign work_pnr/DBS/${STAGE}_setup.invs


timeDesign -postRoute \
    -pathReports \
    -slackReports \
    -numPaths 1000 \
    -prefix fnpj_postRoute \
    -outDir ./rpt/pnr/${STAGE}/${STAGE}_setup

timeDesign -postRoute \
    -hold \
    -pathReports \
    -slackReports \
    -numPaths 1000 \
    -prefix fnpj_postRoute \
    -outDir ./rpt/pnr/${STAGE}/${STAGE}_hold


##############################
# Post-route Hold Optimization
##############################
if 1 {
    # fixing hold
    setOptMode -addInstancePrefix fnpj_postRoute_hold_
    optDesign -postRoute -hold

    saveDesign work_pnr/DBS/${STAGE}_setup.invs

    timeDesign -postRoute \
        -pathReports \
        -slackReports \
        -numPaths 1000 \
        -prefix fnpj_postRoute \
        -outDir ./rpt/pnr/${STAGE}/${STAGE}_setup

    timeDesign -postRoute \
        -hold \
        -pathReports \
        -slackReports \
        -numPaths 1000 \
        -prefix fnpj_postRoute \
        -outDir ./rpt/pnr/${STAGE}/${STAGE}_hold
}


saveDesign work_pnr/DBS/${STAGE}.invs


# run checkers
checkFPlan -reportUtil > rpt/pnr/${STAGE}/check_util.rpt
checkPlace > rpt/pnr/${STAGE}/checkPlace.rpt
verify_drc -limit 0 > rpt/pnr/${STAGE}/verify_drc.rpt


##############################
# Filler insertion
##############################
setFillerMode \
    -core {FILL64 FILL32 FILL16 FILL8 FILL4 FILL2 FILL1} \
    -corePrefix FILLER

addFiller -doDrc false
checkFiller


saveDesign work_pnr/DBS/${STAGE}_filler.invs


##############################
# Export data
##############################
exec mkdir -p output/${STAGE}

# output DEF
defOut -unit 2000 \
    -usedVia \
    -routing \
    output/${STAGE}/[dbget top.name].def.gz


# Export verilog netlist
saveNetlist output/${STAGE}/[dbget top.name].v


# Export LEF file
write_lef_abstract \
    -extractBlockObs \
    -cutObsMinSpacing \
    -specifyTopLayer Metal6 \
    -5.8 \
    -extractBlockPGPinLayers {Metal5 Metal6} \
    output/${STAGE}/[dbget top.name].lef

