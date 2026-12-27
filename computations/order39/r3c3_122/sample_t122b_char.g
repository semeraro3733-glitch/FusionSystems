# Are the single remaining candidates of rule T122b characteristic in S?  (the 22 sample groups of t122b_sample.txt;
# 1 December 2026).  For each: index of E, mover or not, invariant-uniqueness among the subgroups of the same index
# containing Phi, and the test against generators of Aut(S) (autpgrp), with timings.
SetPrintFormattingStatus( "*stdout*", false ); BreakOnError := false;
Read( "r3c3_122/t122.g" );
LoadPackage( "autpgrp", false );
FS39_USE_RADICAL_CHAINS := false;
codes := SplitString( StringFile( "r3c3_122/sample_enum.txt" ), "\n" );
res1 := SplitString( StringFile( "r3c3_122/sample_t122b.txt" ), "\n" );
ks := List( Filtered( res1, l -> PositionSublist( l, "single candidate" ) <> fail ), l -> Int( SplitString( l, ";" )[1] ) );
Print( "groups: ", ks, "\n" );
OverPhi := function( S, d, idx )
    local L, v, n, basis, u;
    L := [];
    if idx = 9 then
        for v in FS39_T122Lines do Add( L, ClosureGroup( d.FrS, Product( [ 1 .. 3 ], i -> d.gens[i]^v[i] ) ) ); od;
    else
        for n in FS39_T122Lines do
            basis := Filtered( FS39_T122Lines, u -> ( u * n ) mod 3 = 0 );
            Add( L, ClosureGroup( d.FrS, List( basis{[ 1, 2 ]}, u -> Product( [ 1 .. 3 ], i -> d.gens[i]^u[i] ) ) ) );
        od;
    fi;
    return L;
end;
Inv := function( X, d )
    return [ Size( Center( X ) ), Size( DerivedSubgroup( X ) ), Exponent( X ), Size( Agemo( X, 3 ) ),
             NilpotencyClassOfGroup( X ), AbelianInvariants( X ), Number( d.good, x -> x in X ),
             Size( Center( DerivedSubgroup( X ) ) ) ];
end;
OUTS := OutputTextFile( "r3c3_122/sample_t122b_char.txt", false ); SetPrintFormattingStatus( OUTS, false );
for k in ks do
    w := SplitString( codes[k], ";" );
    S := PcGroupCode( Int( w[4] ), 3^9 );
    t := Runtime();
    r := FS38_Cheap( S );
    t1 := Runtime() - t;
    d := FS39_T122Good( S );
    rem := FS39_T122Remaining( S, r.cands, d );
    Ec := rem[1].E;
    idx := Index( S, Ec );
    mv := FS39_T122Movers( S, rem );
    t := Runtime();
    L := OverPhi( S, d, idx );
    invs := List( L, X -> Inv( X, d ) );
    invE := Inv( Ec, d );
    nsame := Number( invs, i -> i = invE );
    t2 := Runtime() - t;
    t := Runtime();
    A := AutomorphismGroupPGroup( S );
    ischar := ForAll( A.glAutos, a -> Image( a, Ec ) = Ec ) and ForAll( A.agAutos, a -> Image( a, Ec ) = Ec );
    t3 := Runtime() - t;
    AppendTo( OUTS, k, ";index ", idx, ";movers ", mv, ";good lines ", Length( d.good ), ";same invariant ", nsame,
              ";characteristic ", ischar, ";|Aut(S)| ", A.size, ";ms 1a ", t1, " inv ", t2, " aut ", t3, "\n" );
od;
CloseStream( OUTS );
QUIT;
