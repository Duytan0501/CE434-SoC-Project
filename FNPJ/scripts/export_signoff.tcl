restoreDesign work_pnr/DBS/07_add_filler.invs.dat top
extractRC
streamOut output/pnr/07_signoff/top.gds \
    -mapFile /home/s23521402/PDK_GPDK45/streamOut.map \
    -libName DesignLib \
    -units 2000 \
    -mode ALL
write_sdf -view VIEW_SETUP -recompute_delay_calc output/pnr/07_signoff/top_slow.sdf
saveNetlist -excludeLeafCell \
    -excludeCellInst {FILL64 FILL32 FILL16 FILL8 FILL4 FILL2 FILL1 ANTENNA} \
    output/pnr/07_signoff/top_postlayout_sim.v
exit
