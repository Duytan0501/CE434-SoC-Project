set ROOT /home/s23521402/FNPJ
set STAGE 08_extract_rc

cd $ROOT

set central_path data

source ${central_path}/scripts/common/common_settings.tcl
source ${central_path}/scripts/common/user_settings.tcl
source ${central_path}/scripts/common/config.tcl

# RC Extraction
reset_parasitics

extractRC

# Export SPEF
set OUT_DIR $ROOT/output/pnr/06_route_opt

exec mkdir -p $OUT_DIR

rcOut -spef $OUT_DIR/[dbget top.name]_RC_SLOW.spef \
      -rc_corner RC_SLOW

rcOut -spef $OUT_DIR/[dbget top.name]_RC_FAST.spef \
      -rc_corner RC_FAST
