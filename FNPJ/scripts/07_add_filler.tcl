set ROOT /home/s23521402/FNPJ
set STAGE 07_add_filler

cd $ROOT

set central_path data

source ${central_path}/scripts/common/common_settings.tcl
source ${central_path}/scripts/common/user_settings.tcl
source ${central_path}/scripts/common/config.tcl

exec mkdir -p ./rpt/pnr/${STAGE}

# Filler Insertion
setFillerMode \
    -core {FILL64 FILL32 FILL16 FILL8 FILL4 FILL2 FILL1} \
    -corePrefix FILLER

addFiller -doDrc false

checkFiller

# Save Database
saveDesign work_pnr/DBS/${STAGE}.invs
