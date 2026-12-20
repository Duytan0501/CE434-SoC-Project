
##############################
# Setup
##############################
set ROOT /home/s23521402/FNPJ
set STAGE 05_route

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

setNanoRouteMode -dbProcessNode 45
setNanoRouteMode -quiet -routeInsertAntennaDiode 1
setNanoRouteMode -quiet -routeAntennaCellName ANTENNA
setNanoRouteMode -quiet -timingEngine {}
setNanoRouteMode -quiet -routeWithTimingDriven 1
setNanoRouteMode -quiet -routeWithSiDriven 1
setNanoRouteMode -quiet -routeWithSiPostRouteFix 0
# setNanoRouteMode -quiet -routeStartIteration default
# setNanoRouteMode -quiet -routeBottomRoutingLayer 2
# setNanoRouteMode -quiet -routeTopRoutingLayer 6
setNanoRouteMode -quiet -drouteEndIteration default
setNanoRouteMode -quiet -routeWithTimingDriven true
setNanoRouteMode -quiet -routeWithSiDriven true
setNanoRouteMode -quiet -routeExpAdvancedPinAccess 2
setNanoRouteMode -drouteUseMultiCutViaEffort default

routeDesign -globalDetail


saveDesign work_pnr/DBS/${STAGE}.invs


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


# run checkers
checkPlace > rpt/pnr/${STAGE}/checkPlace.rpt

