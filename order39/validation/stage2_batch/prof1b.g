# profile of Stage 1b and the Aut(S) computation on r3c3 survivors (2 December 2026)
Read( FS39_Path( "scripts/stage1b.g" ) );
for idx in [ 34117, 34118, 5247, 4078 ] do
    S := FS39_Group( 3, 3, idx );
    t := Runtime(); h := FS_AutHandle( S ); t1 := Runtime() - t;
    t := Runtime(); c := FS38_Cheap( S ); t2 := Runtime() - t;
    t := Runtime(); proto := ProtoEssentialSubgroups( S, rec( candidates := List( c.cands, x -> x.E ) ) ); t3 := Runtime() - t;
    S2 := FS39_Group( 3, 3, idx );
    t := Runtime(); r := FS38_Stage1b( S2 ); t4 := Runtime() - t;
    S3 := FS39_Group( 3, 3, idx );
    t := Runtime(); a := AutomorphismGroupPGroup( S3 ); t5 := Runtime() - t;
    Print( "idx ", idx, ": AutHandle ", t1, " ms, Cheap ", t2, " ms, Proto ", t3, " ms; Stage1b whole ", t4, " ms (", r.status, "); autpgrp alone ", t5, " ms; |Aut| ", Size( h.model ), " ispc ", h.ispc, "\n" );
od;
