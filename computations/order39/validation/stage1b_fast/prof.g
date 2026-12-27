# where Stage 1b spends its time on r4c3 survivors (7 December 2026); environment of the batch runner
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage1b.g" ) );
Read( FS39_Path( "scripts/stage2_batch.g" ) );
FS39_Prof1b := function( infile, labels )
    local lines, l, w, S, S2, t, t1, t2, t3, t4, c, h, proto, r;
    lines := Filtered( SplitString( StringFile( infile ), "\n" ), x -> Length( x ) > 0 );
    for l in lines do
        w := SplitString( l, ";" );
        if not Concatenation( "p", w[1], "_", w[2] ) in labels then continue; fi;
        S := PcGroupCode( Int( w[3] ), FS39_ORDER );
        t := Runtime(); c := FS38_Cheap( S ); t2 := Runtime() - t;
        t := Runtime(); h := FS_AutHandle( S ); t1 := Runtime() - t;
        t := Runtime(); proto := ProtoEssentialSubgroups( S, rec( candidates := List( c.cands, x -> x.E ) ) ); t3 := Runtime() - t;
        S2 := PcGroupCode( Int( w[3] ), FS39_ORDER );
        t := Runtime(); r := FS38_Stage1b( S2 ); t4 := Runtime() - t;
        Print( "p", w[1], "_", w[2], ": Cheap ", t2, " ms (", Length( c.cands ), " candidates), AutHandle ", t1, " ms, Proto ", t3,
               " ms; Stage1b whole ", t4, " ms (", r.status, ")\n" );
    od;
end;
