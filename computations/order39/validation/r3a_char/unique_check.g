# Sanity check of FS39_UniqueByInvariants (scripts/r3a_rule.g): on groups of order 3^6 and 3^7, for
# every subgroup N containing Phi(S) of index 3 or 9, "true" must imply that N is characteristic
# (IsCharacteristicSubgroup, through the automorphism group); counts of true / fail per group.
res := [ 0, 0, 0, 0 ];   # unique and char, unique and NOT char (bug), fail and char, fail and not char
for spec in Concatenation( List( [ 1, 7 .. 499 ], i -> [ 729, i ] ), List( [ 3, 97 .. 9309 ], i -> [ 2187, i ] ) ) do
    S := SmallGroup( spec[1], spec[2] );
    if IsAbelian( S ) then continue; fi;
    P := FrattiniSubgroup( S );
    hom := NaturalHomomorphismByNormalSubgroup( S, P );
    V := Image( hom ); d := Length( Pcgs( V ) );
    if d > 5 then continue; fi;
    A := AutomorphismGroup( S );
    for k in [ 1, 2 ] do
        if k >= d then continue; fi;
        for U in Subspaces( GF( 3 )^d, k ) do
            N := PreImage( hom, Subgroup( V, List( NullspaceMat( TransposedMat( BasisVectors( Basis( U ) ) ) ),
                                                   v -> PcElementByExponents( Pcgs( V ), List( v, IntFFE ) ) ) ) );
            u := FS39_UniqueByInvariants( S, N );
            c := ForAll( GeneratorsOfGroup( A ), a -> Image( a, N ) = N );
            if u = true and c then res[1] := res[1] + 1;
            elif u = true then res[2] := res[2] + 1; Print( "BUG: ", spec, " ", N, "\n" );
            elif c then res[3] := res[3] + 1;
            else res[4] := res[4] + 1; fi;
        od;
    od;
od;
Print( "unique & char ", res[1], ", unique & NOT char (must be 0) ", res[2], ", inconclusive & char ", res[3], ", inconclusive & not char ", res[4], "\n" );
QUIT;
