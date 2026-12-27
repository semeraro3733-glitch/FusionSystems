# The search of find_psu8.g with a sharper invariant (13 December 2026, 23:00 UTC).  find_psu8.g runs ANUPQ's
# IsIsomorphicPGroup on every line whose invariants PSinv agree with those of S = S_2; lines 1435 and 1436 of the
# 2187#9107 residual agree but are not isomorphic to S, and each such test computes two standard presentations
# (about 10 minutes and up to 3.4 GB).  Here a line T with PSinv(T) = PSinv(S) is compared first by MaxInv: the
# collected list of [ |Z(M)|, |M'|, exp(M), rank(M), abelian invariants of M and of Z(M) ] over the 121 maximal
# subgroups M (an isomorphism invariant), after the order of Aut(T) (AutPGrp; it separates lines 1435 and 1436 from S:
# |Aut(S)| = 2^5 3^16, |Aut| = 2^5 3^14 and 2^3 3^14, 0.4 s each).  Only when both agree is T compared with S, by the
# standard presentation of S (computed once) against that of T, exactly as IsPqIsomorphicPGroup (anupq/lib/anusp.gi)
# does.
# Lines LFROM .. LTO (default: 1437 to the end); NOPQ := true skips the isomorphism test (a check of MaxInv).
#   run: gap -q -b -o 4g -l ";<repo>/gap" scripts/stage1a.g -c 'PORD := 2187; PID := 9107; LFROM := 1437;' \
#            validation/c3gen/stage9.g validation/r5c3_psu8/find_psu8b.g
if not IsBound( INFILE ) then INFILE := FS39_Path( Concatenation( "validation/c3gen/res9x_2187_", String( PID ), ".txt" ) ); fi;
if not IsBound( LFROM ) then LFROM := 1437; fi;
LoadPackage( "anupq", false ); LoadPackage( "autpgrp", false );
Read( FS39_Path( "validation/r5c3_psu8/psu8_S.g" ) );
PS := PcGroupCode( PSU8_CODE, 3^9 );
PSinv := function( G )
    return [ RankPGroup( G ), PClassPGroup( G ), Size( Centre( G ) ), Size( DerivedSubgroup( G ) ), Exponent( G ),
             AbelianInvariants( G ), List( LowerCentralSeries( G ), Size ), List( PCentralSeries( G, 3 ), Size ),
             AbelianInvariants( Centre( G ) ), Collected( List( ConjugacyClasses( G ), Size ) ) ];
end;
MaxInv := function( G )
    local hom, V, res, W, M, ZM;
    hom := NaturalHomomorphismByNormalSubgroupNC( G, FrattiniSubgroup( G ) );
    V := Image( hom );
    res := [];
    for W in MaximalSubgroups( V ) do
        M := PreImage( hom, W ); ZM := Centre( M );
        Add( res, [ Size( ZM ), Size( DerivedSubgroup( M ) ), Exponent( M ), RankPGroup( M ), AbelianInvariants( M ),
                    AbelianInvariants( ZM ) ] );
    od;
    return Collected( res );
end;
SPof := G -> PqStandardPresentation( PqFpGroupPcGroup( G ) : Prime := 3, ClassBound := PClassPGroup( G ) );
PSi := PSinv( PS );
PSm := MaxInv( PS );
PSaut := AutomorphismGroupPGroup( PS ).size;
PSsp := fail;
Print( "# PSU8 S: invariants ", PSi{[ 1 .. 9 ]}, "; ", Length( PSm ), " kinds of maximal subgroups; |Aut(S)| = ",
       Collected( Factors( PSaut ) ), "\n" );
PSlines := Filtered( SplitString( StringFile( INFILE ), "\n" ), l -> Length( l ) > 0 );
if not IsBound( LTO ) then LTO := Length( PSlines ); fi;
Print( "# ", INFILE, ": ", Length( PSlines ), " lines; lines ", LFROM, " .. ", LTO, "\n" );
PSfound := []; PSnm := 0; PSnmm := 0;
for PSidx in [ LFROM .. LTO ] do
    PSw := SplitString( PSlines[PSidx], " " );
    if PSw[1] <> "R" or Length( PSw[2] ) <> 2 * m then Error( "find_psu8b.g: bad line ", PSidx ); fi;
    PSmat := List( [ 1 .. m ], i -> [ IntChar( PSw[2][2*i-1] ) - 48, IntChar( PSw[2][2*i] ) - 48 ] ) * one;
    PST := PcGroupCode( CodePcGroup( MakeS9( PSmat ) ), 3^9 );
    if PSinv( PST ) = PSi then
        PSnm := PSnm + 1;
        PTaut := AutomorphismGroupPGroup( PST ).size;
        if PTaut <> PSaut then Print( "# line ", PSidx, ": invariants of S, |Aut| = ", Collected( Factors( PTaut ) ), "\n" ); continue; fi;
        if MaxInv( PST ) = PSm then
            PSnmm := PSnmm + 1;
            if IsBound( NOPQ ) and NOPQ then Print( "# line ", PSidx, ": invariants and maximal subgroups of S (not tested: NOPQ)\n" ); continue; fi;
            if PSsp = fail then
                PSsp := SPof( PS ); PSgens := GeneratorsOfGroup( FreeGroupOfFpGroup( PSsp ) );
                Print( "# standard presentation of S computed\n" );
            fi;
            PTsp := SPof( PST );
            PSiso := RelatorsOfFpGroup( PSsp ) = List( RelatorsOfFpGroup( PTsp ),
                         x -> MappedWord( x, GeneratorsOfGroup( FreeGroupOfFpGroup( PTsp ) ), PSgens ) );
            Print( "# line ", PSidx, ": invariants and maximal subgroups of S; isomorphic: ", PSiso, "\n" );
            if PSiso then Add( PSfound, PSidx ); fi;
        else
            Print( "# line ", PSidx, ": invariants of S, maximal subgroups differ\n" );
        fi;
    fi;
od;
Print( "# lines ", LFROM, " .. ", LTO, ": ", PSnm, " with the invariants of S, ", PSnmm, " also with |Aut(S)| and its maximal subgroups; ",
       "isomorphic to S: ", PSfound, "\n" );
QUIT;
