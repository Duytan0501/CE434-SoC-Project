global STAGE

puts "FNPJ:: Save placeOnly dbs"

saveDesign work_pnr/DBS/${STAGE}_placeOnly.invs

timeDesign -preCTS -pathReports -slackReports -numPaths 1000 \
    -prefix fnpj_place \
    -outDir ./rpt/pnr/${STAGE}/${STAGE}_setup_placeOnly

