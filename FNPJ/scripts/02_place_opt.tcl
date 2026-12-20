
##############################
# Setup
##############################

set ROOT /home/s23521402/FNPJ
set STAGE 02_place_opt

cd $ROOT

set report_dir rpt/pnr
set stage_rpt ${report_dir}/${STAGE}

if {[glob -nocomplain $stage_rpt] == ""} {
    exec mkdir $stage_rpt
}

source ./data/scripts/common/common_settings.tcl
source ./data/scripts/common/user_settings.tcl
source ./data/scripts/common/config.tcl

####################
## Placement
####################
setOptMode -fixFanoutLoad true

place_opt_design

refinePlace

#place_design
#
#timeDesign -preCTS -pathReports -slackReports -numPaths 1000 \
#    -prefix place_opt -outDir ./rpt/pnr/${STAGE}
#
#saveDesign work_pnr/DBS/${STAGE}.invs
#return

# check legality
checkPlace

setTieHiLoMode -reset

setTieHiLoMode -cell $TIE_CELL \
    -maxFanOut $TIE_FANOUT \
    -honorDontTouch false \
    -createHierPort false

addTieHiLo -cell $TIE_CELL -prefix TIE

saveDesign work_pnr/DBS/${STAGE}.invs

timeDesign -preCTS \
    -pathReports \
    -slackReports \
    -numPaths 1000 \
    -prefix fnpj_place \
    -outDir ./rpt/pnr/${STAGE}/${STAGE}_setup


