# Stage 2 up to the U-test only (pclass2/run_pc2fibre_utest.sh): the Borel subgroups are not computed.
# If the U-test of the setup (scripts/utest.g, with the reflection refinement) decides the group,
# FS39_RunStage2 writes its result as usual (0 systems); otherwise the setup stops with the error
# below when it reaches BorelSubgroups, without a result, and the group is left to the workers of
# pclass2/run_pc2fibre.sh.
MakeReadWriteGlobal( "BorelSubgroups" );
BorelSubgroups := function( arg ) Error( "FS39_UTEST_ONLY: the U-test does not decide the group; the Borel subgroups are left to the workers" ); end;
