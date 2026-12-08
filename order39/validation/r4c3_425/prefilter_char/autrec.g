# Comparison of FS39_CharacteristicSubgroupTestCands (scripts/stage1b.g from 8 December 2026, 22:30 UTC: Aut(E) from
# the candidate records of Stage 1a) with the package test FS_CharacteristicSubgroupTest, on the candidates left by
# pattern32.g and e34.g, as in FS39_PreFilter1b.  INFILE: code lines idx;729;425;node;code (or idx;...;code with the
# code in field 5).  One line per group: index, both outcomes, both times (ms).
Read( "validation/r4c3_425/prefilter_char/autrec_fn.g" );
OUT := OutputTextFile( OUTFILE, false ); SetPrintFormattingStatus( OUT, false );
for l in SplitString( StringFile( INFILE ), "\n" ) do
    w := SplitString( l, ";" );
    if Length( w ) < 5 then continue; fi;
    S := PcGroupCode( Int( w[5] ), 3^9 );
    r := FS38_Cheap( S );
    if r.status <> "survive" then AppendTo( OUT, w[1], ";1a reject\n" ); continue; fi;
    r := rec( status := r.status, inv := r.inv, cands := List( r.cands, function( c )
             local d;
             d := ShallowCopy( c );
             d.E := SubgroupNC( S, GeneratorsOfGroup( c.E ) );
             return d;
         end ) );
    f := FS39_Pattern32Filter( S, r );
    if f <> fail then if f.status = "reject" then AppendTo( OUT, w[1], ";p32 reject\n" ); continue; fi; r := f.cheap; fi;
    g := FS39_E34Filter( S, r );
    if g <> fail then if g.status = "reject" then AppendTo( OUT, w[1], ";e34 reject\n" ); continue; fi; r := g.cheap; fi;
    h := FS_AutHandle( S );          # computed once, for both tests
    t0 := Runtime();
    cnew := FS39_CharacteristicSubgroupTestCands( r.cands, S );
    t1 := Runtime();
    cold := FS_CharacteristicSubgroupTest( List( r.cands, c -> c.E ), S );
    t2 := Runtime();
    AppendTo( OUT, w[1], ";new ", cnew, " ", t1 - t0, ";old ", cold, " ", t2 - t1, ";cands ", List( r.cands, c -> Size( c.E ) ),
              ";aut fields ", List( r.cands, c -> IsBound( c.aut ) and IsRecord( c.aut ) ), "\n" );
od;
CloseStream( OUT );
QUIT;
