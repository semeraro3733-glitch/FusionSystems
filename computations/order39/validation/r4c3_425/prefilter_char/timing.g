# timing of the steps of the new Stage 1b prefilter on q425 survivors: FS38_Cheap, Aut(S), the characteristic-subgroup
# test on all candidates of Stage 1a, pattern32, e34, the test on the candidates left
OUT := OutputTextFile( OUTFILE, false ); SetPrintFormattingStatus( OUT, false );
for l in SplitString( StringFile( INFILE ), "\n" ) do
    w := SplitString( l, ";" );
    if Length( w ) < 5 then continue; fi;
    S := PcGroupCode( Int( w[5] ), 3^9 );
    t0 := Runtime();
    r := FS38_Cheap( S );
    t1 := Runtime();
    if r.status <> "survive" then AppendTo( OUT, w[1], ";1a reject\n" ); continue; fi;
    r := rec( status := r.status, inv := r.inv, cands := List( r.cands, function( c )
             local d;
             d := ShallowCopy( c );
             d.E := SubgroupNC( S, GeneratorsOfGroup( c.E ) );
             return d;
         end ) );
    h := FS_AutHandle( S );
    t2 := Runtime();
    c0 := FS_CharacteristicSubgroupTest( List( r.cands, c -> c.E ), S );
    t3 := Runtime();
    f := FS39_Pattern32Filter( S, r );
    st := "p32 n/a";
    if f <> fail then st := f.status; if f.status <> "reject" then r := f.cheap; fi; fi;
    t4 := Runtime();
    g := "n/a";
    if f = fail or f.status <> "reject" then
        g := FS39_E34Filter( S, r );
        if g <> fail then if g.status <> "reject" then r := g.cheap; fi; g := g.status; else g := "e34 n/a"; fi;
    fi;
    t5 := Runtime();
    c1 := FS_CharacteristicSubgroupTest( List( r.cands, c -> c.E ), S );
    t6 := Runtime();
    AppendTo( OUT, w[1], ";cheap ", t1 - t0, ";aut ", t2 - t1, ";char0 ", c0, " ", t3 - t2, ";p32 ", st, " ", t4 - t3,
              ";e34 ", g, " ", t5 - t4, ";char1 ", c1, " ", t6 - t5, ";ncands ", Length( r.cands ), "\n" );
od;
CloseStream( OUT );
QUIT;
