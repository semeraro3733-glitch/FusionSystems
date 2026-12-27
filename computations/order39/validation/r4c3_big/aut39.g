# |Aut(S)| (autpgrp) for the groups of the families q469, q453, q440 (validation/r4c3_big/notes.md, section
# "Aut(S) a 3-group"; 8 December 2026).  For each unit line "<idx> <36 digits of P> <mask> <node> <orbit size mod T>"
# of units<PID>/u<i>.txt.gz the output line is
#   <idx>;<mask>;<|Aut(S)|>;<3'-part of |Aut(S)|>;<3'-part predicted by the ladder>
# where the prediction is the 3'-part of |Stab(node)| / (orbit size mod T) (nodes<PID>.txt).  A group with
# 3'-part 1 is excluded by Lemmas T469, P, N of the notes (except #453 groups with the M1 bit 4 in their mask).
#   usage: gap -q par39.g aut39.g -c 'FS39_AutUnit( PID, "u<i>.txt", "nodeorders.txt", "out.txt" ); QUIT;'
# (the unit uncompressed; nodeorders.txt has lines "<node> <order of the node stabiliser>").  Resumable: indices
# already in out.txt are skipped.
LoadPackage( "autpgrp" );
FS39_P3 := function( n ) while n mod 3 = 0 do n := n / 3; od; return n; end;
FS39_AutUnit := function( pid, infile, nodefile, outfile )
    local ord, l, w, done, d, P, S, A, pred, n;
    ord := [];
    for l in SplitString( StringFile( nodefile ), "\n" ) do
        w := SplitString( l, " " );
        if Length( w ) >= 2 then ord[ Int( w[1] ) ] := Int( w[2] ); fi;
    od;
    done := [];
    if IsReadableFile( outfile ) then
        for l in SplitString( StringFile( outfile ), "\n" ) do
            w := SplitString( l, ";" );
            if Length( w ) = 5 then AddSet( done, Int( w[1] ) ); fi;
        od;
    fi;
    n := 0;
    for l in SplitString( StringFile( infile ), "\n" ) do
        w := SplitString( l, " " );
        if Length( w ) < 5 or Int( w[1] ) in done then continue; fi;
        d := List( w[2], c -> IntChar( c ) - 48 );
        P := List( [ 0 .. 11 ], i -> d{[ 3 * i + 1 .. 3 * i + 3 ]} );
        S := PcGroupCode( CodePcGroup( MakeS39( pid, P ) ), 3^9 );
        if Size( S ) <> 3^9 then Error( "order" ); fi;
        A := AutomorphismGroupPGroup( S );
        pred := FS39_P3( ord[ Int( w[4] ) ] ) / FS39_P3( Int( w[5] ) );
        AppendTo( outfile, w[1], ";", w[3], ";", A.size, ";", FS39_P3( A.size ), ";", pred, "\n" );
        n := n + 1;
    od;
    return n;
end;
