# For groups S of 3-class 3 with |P_2(S)| = 3 (descendants of parents of order 3^8; R = rank): does S have a maximal
# subgroup of 3-class <= 2, or a subgroup E with Phi(S) < E, |S:E| = 9, 3-class(E) <= 2 and |E:Phi(E)| >= 81?
# (2 December 2026; necessary-condition probe, see validation/c3plan/README.md.)  Also Stage 1a.
SetPrintFormattingStatus( "*stdout*", false );
if not IsBound( SEED ) then SEED := 1; fi;
OUT := FS39_Path( Concatenation( "work/c3plan/pclass_test_r", String( R ), ".out" ) );
OUTS := OutputTextFile( OUT, true ); SetPrintFormattingStatus( OUTS, false );
Reset( GlobalMersenneTwister, SEED ); Reset( GlobalRandomSource, SEED );
pl := Filtered( GRPS39_CLASS_MATRIX[R][3], x -> x[1] = 6561 );
PC3 := function( E ) local s; s := PCentralSeries( E, 3 ); return Length( s ) - 1; end;
for j in [ 1 .. NPAR ] do
    x := Random( pl );
    Q := SmallGroup( x[1], x[2] );
    desc := PqDescendants( Q : StepSize := 1 );
    desc := Filtered( desc, S -> RankPGroup( S ) = R and PClassPGroup( S ) = 3 );
    for i in Set( List( [ 1 .. Minimum( NPER, x[3] ) ], k -> Random( [ 1 .. x[3] ] ) ) ) do
        S := PcGroupCode( CodePcGroup( desc[i] ), 3^9 );
        t := Runtime();
        PhiS := FrattiniSubgroup( S );
        hom := NaturalHomomorphismByNormalSubgroup( S, PhiS );
        V := Image( hom );
        maxs := List( MaximalSubgroups( V ), X -> PreImage( hom, X ) );
        nmax := Number( maxs, E -> PC3( E ) <= 2 );
        sub9 := List( Filtered( NormalSubgroups( V ), X -> Index( V, X ) = 9 ), X -> PreImage( hom, X ) );
        n9 := Number( sub9, E -> PC3( E ) <= 2 and Index( E, FrattiniSubgroup( E ) ) >= 81 );
        t := Runtime() - t;
        t2 := Runtime();
        res := CALL_WITH_CATCH( FS38_Cheap, [ S ] );
        t2 := Runtime() - t2;
        if res[1] then line := FS38_Line( i, res[2] ); else line := "error"; fi;
        AppendTo( OUTS, x[1], "#", x[2], " age ", i, ": max 3-class<=2: ", nmax, "/", Length( maxs ), ", index 9 3-class<=2 & |E:Phi(E)|>=81: ", n9, "/", Length( sub9 ), " (", t, " ms); Stage 1a: ", line{[ 1 .. Minimum( 160, Length( line ) ) ]}, " (", t2, " ms)\n" );
    od;
od;
QUIT;
