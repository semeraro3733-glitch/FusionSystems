#############################################################################
##
##  generate_r7c3.g   The 47 groups of order 3^9, rank 7 and p-class 3.
##
##  GRPS39 counts 47 such groups: the immediate descendants of 6561#1396067
##  (7 groups) and of 6561#1396068 (40 groups, not in its library).  The
##  parents are C_9 x 3^6 and 3^(1+2)_+ x 3^5, and anupq does not finish for
##  them.  So the groups are written down here.
##
##  A group S of order 3^9 with rank 7 and p-class 3 has |Phi(S)| = 9.
##
##  * If S has an elementary abelian direct factor, then S = S_1 x C_3, with
##    S_1 of order 3^8, rank 6 and p-class 3, and S_1 is unique up to
##    isomorphism (Krull-Schmidt).  The groups of rank 6 in the library of
##    order 3^8 (sglppow) are SmallGroup(6561, i), 1395462 <= i <= 1396066.
##    39 of them have p-class 3.
##  * Otherwise Omega_1(Z(S)) <= Phi(S).  If Phi(S) is central, it is cyclic
##    (an elementary abelian central Phi(S) gives p-class 2).  If not,
##    |Phi(S) meet Z(S)| = 3.  Either way Z(S) is cyclic.  Example: the
##    central product S_0 o 3^(1+2)_+ over Omega_1(Z(S_0)), where S_0 is one
##    of the 8 groups of order 3^7, rank 5 and p-class 3 with cyclic centre
##    (SmallGroup(2187, i), i = 9275, 9294 .. 9300).
##
##  The 39 + 8 = 47 groups are pairwise non-isomorphic.  Two of the 39 differ
##  by Krull-Schmidt.  The 8 have cyclic centres and pairwise different
##  invariants (checked below).  So these are all the groups of the family.
##  Check: the parent S/P_2(S) of each group (abelian for 6561#1396067)
##  agrees with the GRPS39 counts 7 and 40.  The numbering in
##  data/groups/r7c3.txt is ours: 1-39 the products S_1 x C_3 in the order
##  of i, 40-47 the central products in the order of i; the age field is 0.
##
##  usage: gap -q -b -l ";<repo>/gap" scripts/generate_r7c3.g -c 'FS39_GenerateR7C3(); QUIT;'
##
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/generate_special.g" ) );
LoadPackage( "sglppow", false );

# P_2(S) (lower exponent-3 central series) of a 3-group S
FS39_P2 := function( S )
    return PCentralSeries( S, 3 )[3];
end;

# invariants of the 8 central products: cheap ones, and (for the groups which these do not
# separate) statistics of the 1093 maximal subgroups
FS39_R7C3Invariants := function( S )
    local Z, P, Z2, ord;
    Z := Centre( S ); P := FrattiniSubgroup( S );
    Z2 := UpperCentralSeries( S ); Z2 := Z2[ Length( Z2 ) - 2 ];
    ord := Collected( List( AsList( S ), Order ) );
    return [ Size( Z ), Exponent( S ), Size( DerivedSubgroup( S ) ), IsCyclic( P ),
             Size( Centre( P ) ), IsAbelian( S / FS39_P2( S ) ), ord,
             Size( Centre( S / Z ) ), NrConjugacyClasses( S ), Size( Z2 ), Exponent( Z2 ) ];
end;
FS39_R7C3MaxInvariants := function( S )
    local hom, res, H, M;
    hom := NaturalHomomorphismByNormalSubgroup( S, FrattiniSubgroup( S ) );
    res := [];
    for H in MaximalSubgroups( Image( hom ) ) do
        M := PreImage( hom, H );    # (a new subgroup each time, so that its attributes are not kept)
        Add( res, [ Size( Centre( M ) ), Exponent( M ), Size( DerivedSubgroup( M ) ), Size( Omega( M, 3, 1 ) ) ] );
    od;
    return Collected( res );
end;

# as FS39_WriteFamilyFile, with one parent (of order 6561) per group
FS39_WriteFamilyFileParents := function( r, c, groups, parents )
    local file, out, k, G;
    file := FS39_Path( "data/groups/", FS39_FamilyName( r, c ), ".txt" );
    out := OutputTextFile( file, false ); SetPrintFormattingStatus( out, false );
    for k in [ 1 .. Length( groups ) ] do
        G := groups[k];
        if Size( G ) <> 3^9 or RankPGroup( G ) <> r or PClassPGroup( G ) <> c then Error( "wrong group in the family ", r, " ", c ); fi;
        AppendTo( out, k, ";6561;", parents[k], ";0;", CodePcGroup( G ), "\n" );
    od;
    CloseStream( out );
end;

FS39_GenerateR7C3 := function()
    local L, parent, i, S1, S, idsC, j, S0, Z0, w, E, z, D, e1, e2, N, hom, Q, inv, tied, a, n1;
    L := []; parent := [];
    # the products S_1 x C_3
    for i in [ 1395462 .. 1396066 ] do
        S1 := SmallGroup( 6561, i );
        if RankPGroup( S1 ) <> 6 then Error( "6561#", i, " has not rank 6" ); fi;
        if PClassPGroup( S1 ) = 3 then
            Add( L, Image( IsomorphismPcGroup( DirectProduct( S1, CyclicGroup( 3 ) ) ) ) );
        fi;
    od;
    n1 := Length( L );
    if n1 <> 39 then Error( "expected 39 groups S_1 x C_3, found ", n1 ); fi;
    # the central products S_0 o 3^(1+2)_+
    idsC := [];
    for j in [ 1 .. NrSmallGroups( 2187 ) ] do
        S0 := SmallGroup( 2187, j );
        if RankPGroup( S0 ) = 5 and PClassPGroup( S0 ) = 3 and IsCyclic( Centre( S0 ) ) then Add( idsC, j ); fi;
    od;
    if idsC <> Concatenation( [ 9275 ], [ 9294 .. 9300 ] ) then Error( "unexpected groups S_0: ", idsC ); fi;
    E := ExtraspecialGroup( 27, 3 );
    z := First( AsList( Centre( E ) ), x -> not IsOne( x ) );
    for j in idsC do
        S0 := SmallGroup( 2187, j );
        Z0 := Centre( S0 );
        w := First( AsList( Omega( Z0, 3, 1 ) ), x -> not IsOne( x ) );
        D := DirectProduct( S0, E ); e1 := Embedding( D, 1 ); e2 := Embedding( D, 2 );
        N := Subgroup( D, [ Image( e1, w ) * Image( e2, z )^-1 ] );
        if Size( N ) <> 3 or not IsCentral( D, N ) then Error( "central product" ); fi;
        hom := NaturalHomomorphismByNormalSubgroup( D, N );
        Q := Image( IsomorphismPcGroup( Image( hom ) ) );
        if not IsCyclic( Centre( Q ) ) then Error( "the central product has a non-cyclic centre" ); fi;
        Add( L, Q );
    od;
    inv := List( L{[ n1 + 1 .. Length( L ) ]}, FS39_R7C3Invariants );
    tied := Filtered( [ 1 .. 8 ], a -> Number( inv, x -> x = inv[a] ) > 1 );
    Print( "central products not separated by the cheap invariants: S_0 = SmallGroup(2187, i), i in ", idsC{ tied }, "\n" );
    for a in [ 1 .. 8 ] do
        if a in tied then Add( inv[a], FS39_R7C3MaxInvariants( L[ n1 + a ] ) ); else Add( inv[a], fail ); fi;
    od;
    if Length( Set( inv ) ) <> 8 then Error( "the 8 central products are not separated by the invariants" ); fi;
    for S in L{[ 1 .. n1 ]} do
        if IsSubset( FrattiniSubgroup( S ), Omega( Centre( S ), 3, 1 ) ) then Error( "no elementary abelian direct factor" ); fi;
    od;
    # the parents
    for S in L do
        Q := S / FS39_P2( S );
        if Size( Q ) <> 6561 or RankPGroup( Q ) <> 7 then Error( "parent" ); fi;
        if IsAbelian( Q ) then
            if Exponent( Q ) <> 9 then Error( "abelian parent of exponent 3" ); fi;
            Add( parent, 1396067 );
        else
            if Exponent( Q ) <> 3 or Size( Centre( Q ) ) <> 729 then Error( "parent is not 3^(1+2)_+ x 3^5" ); fi;
            Add( parent, 1396068 );
        fi;
    od;
    if Number( parent, a -> a = 1396067 ) <> 7 or Number( parent, a -> a = 1396068 ) <> 40 then
        Error( "the parents do not agree with GRPS39: ", Collected( parent ) );
    fi;
    FS39_WriteFamilyFileParents( 7, 3, L, parent );
    Print( "rank 7, p-class 3: ", Length( L ), " groups (39 products S_1 x C_3, 8 central products S_0 o 3^(1+2)_+); ",
           "parents ", Collected( parent ), "\n" );
end;
