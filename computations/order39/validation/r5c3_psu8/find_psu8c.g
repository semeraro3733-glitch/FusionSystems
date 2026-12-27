# find_psu8b.g with the standard presentation of S = S_2 kept on disk and two more invariants before ANUPQ
# (13 December 2026, about 23:05 UTC).  find_psu8b.g stopped at line 1510 of the 2187#9107 residual: the line has the
# invariants PSinv, |Aut| and MaxInv of S, and the pq process of its standard presentation was killed by the memory
# limit of the machine (3.4 GB; dmesg, 23:05 UTC).  Here:
#  * the standard presentation of S is read from psu8_S_sp.g (the letter representations of its relators), or computed
#    and written there the first time it is needed, so that a rerun computes only the presentations of the lines;
#  * a line with the invariants, |Aut| and MaxInv of S is compared first by ClassInv (over the conjugacy classes x:
#    the order of x, the class size, and the abelian invariants, derived length and centre order of C(x)) and by
#    Index9Inv (over the 1 210 subgroups of index 9 containing Phi: centre, derived subgroup, exponent, rank, abelian
#    invariants), both isomorphism invariants; only when these agree too are the standard presentations compared, as
#    IsPqIsomorphicPGroup (anupq/lib/anusp.gi) does: the relators of T, with the generators of T mapped to those of S,
#    must be the relators of S, i.e. the letter representations must be equal.
# Lines LFROM .. LTO (default: 1510 to the end).
# Result (find_psu8c_9107.out, 23:31 UTC): line 1510 is isomorphic to S (standard presentations equal); of lines
# 1510-2067, 9 have the invariants PSinv of S, and only line 1510 also has |Aut| and MaxInv of S.  With
# find_psu8_9107.out (lines 1-1436) and find_psu8b_9107.out (lines 1437-1509): exactly one of the 2 067 lines is
# isomorphic to S, line 1510 = p9.119983.
#   run: gap -q -b -o 4g -l ";<repo>/gap" scripts/stage1a.g -c 'PORD := 2187; PID := 9107; LFROM := 1510;' \
#            validation/c3gen/stage9.g validation/r5c3_psu8/find_psu8c.g
if not IsBound( INFILE ) then INFILE := FS39_Path( Concatenation( "validation/c3gen/res9x_2187_", String( PID ), ".txt" ) ); fi;
if not IsBound( LFROM ) then LFROM := 1510; fi;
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
ClassInv := function( G )
    local res, c, x, C;
    res := [];
    for c in ConjugacyClasses( G ) do
        x := Representative( c ); C := Centralizer( G, x );
        Add( res, [ Order( x ), Size( c ), AbelianInvariants( C ), DerivedLength( C ), Size( Centre( C ) ) ] );
    od;
    return Collected( res );
end;
Index9Inv := function( G )
    local hom, V, pcgs, d, res, B, W, M;
    hom := NaturalHomomorphismByNormalSubgroupNC( G, FrattiniSubgroup( G ) );
    V := Image( hom ); pcgs := Pcgs( V ); d := Length( pcgs );
    res := [];
    # the subgroups of index 9 of the elementary abelian group V = G/Phi(G): the subspaces of codimension 2
    for B in Subspaces( FullRowSpace( GF(3), d ), d - 2 ) do
        W := SubgroupNC( V, List( Basis( B ), v -> PcElementByExponents( pcgs, List( v, IntFFE ) ) ) );
        M := PreImage( hom, W );
        Add( res, [ Size( Centre( M ) ), Size( DerivedSubgroup( M ) ), Exponent( M ), RankPGroup( M ),
                    AbelianInvariants( M ), AbelianInvariants( Centre( M ) ) ] );
    od;
    return Collected( res );
end;
SPof := G -> PqStandardPresentation( PqFpGroupPcGroup( G ) : Prime := 3, ClassBound := PClassPGroup( G ) );
SPext := P -> [ Length( GeneratorsOfGroup( FreeGroupOfFpGroup( P ) ) ), List( RelatorsOfFpGroup( P ), ExtRepOfObj ) ];
PSspfile := FS39_Path( "validation/r5c3_psu8/psu8_S_sp.g" );
PSspext := fail;
if IsReadableFile( PSspfile ) then
    Read( PSspfile ); PSspext := PSU8_SPEXT;
    Print( "# standard presentation of S read from psu8_S_sp.g: ", PSspext[1], " generators, ", Length( PSspext[2] ), " relators\n" );
fi;
PSi := PSinv( PS );
PSm := MaxInv( PS );
PSaut := AutomorphismGroupPGroup( PS ).size;
PSc := fail; PS9 := fail;
Print( "# PSU8 S: invariants ", PSi{[ 1 .. 9 ]}, "; ", Length( PSm ), " kinds of maximal subgroups; |Aut(S)| = ",
       Collected( Factors( PSaut ) ), "\n" );
PSlines := Filtered( SplitString( StringFile( INFILE ), "\n" ), l -> Length( l ) > 0 );
if not IsBound( LTO ) then LTO := Length( PSlines ); fi;
Print( "# ", INFILE, ": ", Length( PSlines ), " lines; lines ", LFROM, " .. ", LTO, "\n" );
PSfound := []; PSnm := 0; PSnmm := 0; PSnpq := 0;
for PSidx in [ LFROM .. LTO ] do
    PSw := SplitString( PSlines[PSidx], " " );
    if PSw[1] <> "R" or Length( PSw[2] ) <> 2 * m then Error( "find_psu8c.g: bad line ", PSidx ); fi;
    PSmat := List( [ 1 .. m ], i -> [ IntChar( PSw[2][2*i-1] ) - 48, IntChar( PSw[2][2*i] ) - 48 ] ) * one;
    PST := PcGroupCode( CodePcGroup( MakeS9( PSmat ) ), 3^9 );
    if PSinv( PST ) = PSi then
        PSnm := PSnm + 1;
        PTaut := AutomorphismGroupPGroup( PST ).size;
        if PTaut <> PSaut then Print( "# line ", PSidx, ": invariants of S, |Aut| = ", Collected( Factors( PTaut ) ), "\n" ); continue; fi;
        if MaxInv( PST ) <> PSm then Print( "# line ", PSidx, ": invariants of S, maximal subgroups differ\n" ); continue; fi;
        PSnmm := PSnmm + 1;
        if PSc = fail then PSc := ClassInv( PS ); PS9 := Index9Inv( PS );
            Print( "# S: ", Length( PSc ), " kinds of classes, ", Sum( PS9, x -> x[2] ), " subgroups of index 9 containing Phi\n" );
        fi;
        if ClassInv( PST ) <> PSc then Print( "# line ", PSidx, ": invariants, |Aut| and maximal subgroups of S; classes differ\n" ); continue; fi;
        if Index9Inv( PST ) <> PS9 then Print( "# line ", PSidx, ": invariants, |Aut|, maximal subgroups and classes of S; subgroups of index 9 differ\n" ); continue; fi;
        if IsBound( NOPQ ) and NOPQ then Print( "# line ", PSidx, ": all invariants of S (not tested: NOPQ)\n" ); continue; fi;
        if PSspext = fail then
            PSspext := SPext( SPof( PS ) );
            PrintTo( PSspfile, "# The standard presentation of S_2 (ANUPQ PqStandardPresentation, Prime 3, class 3), written by\n",
                     "# find_psu8c.g: [ number of generators, letter representations of the relators ].\n",
                     "PSU8_SPEXT := ", PSspext, ";\n" );
            Print( "# standard presentation of S computed and written to psu8_S_sp.g\n" );
        fi;
        PSnpq := PSnpq + 1;
        PTspext := SPext( SPof( PST ) );
        PSiso := PTspext = PSspext;
        Print( "# line ", PSidx, ": all invariants of S; standard presentations equal (isomorphic): ", PSiso, "\n" );
        if PSiso then Add( PSfound, PSidx ); fi;
    fi;
od;
Print( "# lines ", LFROM, " .. ", LTO, ": ", PSnm, " with the invariants of S, ", PSnmm, " also with |Aut(S)| and its maximal subgroups, ",
       PSnpq, " compared by ANUPQ; isomorphic to S: ", PSfound, "\n" );
QUIT;
