
##############################
# Setup
##############################
set ROOT /home/s23521402/FNPJ
set STAGE 04_CTS_opt

cd $ROOT

# limitations under the License.
set central_path data

source ${central_path}/scripts/common/common_settings.tcl
source ${central_path}/scripts/common/user_settings.tcl
source ${central_path}/scripts/common/config.tcl

exec mkdir -p ./rpt/pnr/${STAGE}

####################


####################
## set dont use
####################
# set dont_use_cells sg13g2_IOPad*
# set_dont_use $dont_use_cells


# Original option: -enableMultipleDriveNet 1

setAnalysisMode \
    -cppr both \
    -clockGatingCheck 1 \
    -timeBorrowing 1 \
    -useOutputPinCap 1 \
    -sequentialConstProp 1 \
    -timingSelfLoopsNoSkew 0 \
    -clkSrcPath 1 \
    -warn 1 \
    -usefulSkew 1 \
    -analysisType onChipVariation \
    -skew true \
    -clockPropagation sdcControl \
    -log 1


# update_analysis_view -name func_view_wc \
    -constraint_mode func_mode_prop

# update_analysis_view -name func_view_bc \
    -constraint_mode func_mode_prop

# set_analysis_view -update_timing

set_analysis_view \
    -setup [all_setup_analysis_views] \
    -hold [all_hold_analysis_views]

set_interactive_constraint_modes \
    [all_constraint_modes -active]


#clearClockDomains
#setClockDomains -all
#set_interactive_constraint_modes {func_mode_prop}

set_propagated_clock [all_clocks]

redirect -quiet {
    set honorDomain [getAnalysisMode -honorClockDomains]
} > /dev/null


#report path group options
reportPathGroupOptions


setOptMode \
    -fixCap true \
    -fixTran true \
    -fixFanoutLoad true

setOptMode -addInstancePrefix fnpj_postCTS_setup


# fix setup
optDesign -postCTS \
    -expandedViews \
    -timingDebugReport \
    -outDir ./rpt/pnr/${STAGE}_setup


saveDesign work_pnr/DBS/${STAGE}_setup.invs

#return

timeDesign -postCTS \
    -hold \
    -pathReports \
    -slackReports \
    -numPaths 1000 \
    -prefix fnpj_postCTS \
    -outDir ./rpt/pnr/${STAGE}/${STAGE}_hold


# fix hold
setOptMode -addInstancePrefix fnpj_postCTS_hold

optDesign -postCTS \
    -hold \
    -expandedViews \
    -timingDebugReport \
    -outDir ./rpt/pnr/${STAGE}_hold


saveDesign work_pnr/DBS/${STAGE}_hold.invs


timeDesign -postCTS \
    -pathReports \
    -slackReports \
    -numPaths 1000 \
    -prefix fnpj_postCTS \
    -outDir ./rpt/pnr/${STAGE}/${STAGE}_Opt_setup

timeDesign -postCTS \
    -hold \
    -pathReports \
    -slackReports \
    -numPaths 1000 \
    -prefix fnpj_postCTS \
    -outDir ./rpt/pnr/${STAGE}/${STAGE}_Opt_hold


# save final db
saveDesign work_pnr/DBS/${STAGE}.invs


checkFPlan -reportUtil > rpt/pnr/${STAGE}/check_util.rpt
checkDesign -all > rpt/pnr/${STAGE}/check_design.rpt
checkPlace > rpt/pnr/${STAGE}/checkPlace.rpt

reportCongestion \
    -overflow \
    -includeBlockage \
    -hotSpot \
    > rpt/pnr/${STAGE}/reportCongestion.rpt

