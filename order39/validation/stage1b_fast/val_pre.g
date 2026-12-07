FS39_USE_E34 := true; FS39_USE_TABLEFILTER := true;
Read( "/tmp/claude-0/-home-user-fusionsystems/cda788a2-df33-54cd-8757-e1680b93e5e1/scratchpad/r4c3_s2/phase2.g" );
FS39_USE_E34 := true; FS39_USE_TABLEFILTER := true;
# the three Stage 1a shortcuts with the same outcome (as in scripts/stage1a.g)
Read( FS39_Path( "scripts/radical_chains.g" ) );
Read( FS39_Path( "scripts/stage1a_shortcuts.g" ) );
Read( FS39_Path( "scripts/stage1a_omega.g" ) );
Read( "/tmp/claude-0/-home-user-fusionsystems/cda788a2-df33-54cd-8757-e1680b93e5e1/scratchpad/s1bfast/prefilter.g" );
Print( "prefilter: ", FS39_PREFILTER_E34, "\n" );
Print( "shortcuts: ", [ FS39_USE_RADICAL_CHAINS, FS38_CENTRIC_BY_FAITHFUL, FS38_TYPE_LATE, FS39_KERNEL_CM, FS39_OMEGA_BY_CLASSES ], "\n" );
