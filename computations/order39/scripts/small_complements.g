#############################################################################
##
##  small_complements.g   Complements in a small subgroup N of Out(P) through the action of N on a few orbits
##                        (25 December 2026, helper B; a proposal, read after ../order38 and the package)
##
##  FS_ComplementsThroughPPrimeCore( OK, R, nat, Kbar, p ) (package, lib/closures.gi) ends with
##  ComplementClassesRepresentatives( N, C ), N = N_OK(Dt), C = N_R(Dt).  For the class of order 3^8 of p9.131075
##  this N has order 9720 and C is elementary abelian of order 81, but they are permutation groups on the 77760
##  points of Out(P) (4 bytes per point above 65536 points: 311 kB per permutation), and the natural homomorphism
##  of N by C (NaturalHomomorphismByNormalSubgroup, at the start of the library's method) fills more than 1.3 GB;
##  it is the second growth of the memory in the setups of the parts v1 of p9.131075 (above -o 4g).  For p9.131080 (58320
##  points, 2 bytes per point) the same call takes 105 s and 0.6 GB.
##
##  Here N is replaced by its action on a union X of a few of its orbits on which it acts faithfully (p9.131075: 720
##  points).  The orbits are taken in the order of their lengths, and one is added only if the image grows, until
##  the image has the order of N; so phi: N -> Sym(X) is an isomorphism onto its image.  K is a complement of C in N
##  if and only if phi(K) is one of phi(C) in phi(N), and two are conjugate under N if and only if their images are
##  conjugate under phi(N).  So the preimages of representatives of the classes of complements of phi(C) in phi(N)
##  are representatives of the classes of complements of C in N.
##
##  Used when N is a permutation group with more than FS39_SMALLCOMP_DEGREE moved points and at most
##  FS39_SMALLCOMP_MAXSIZE elements, and when X has at most half of the moved points; otherwise the call of the package.
##
if not IsBound( FS39_SMALLCOMP ) then FS39_SMALLCOMP := true; fi;
if not IsBound( FS39_SMALLCOMP_DEGREE ) then FS39_SMALLCOMP_DEGREE := 5000; fi;
if not IsBound( FS39_SMALLCOMP_MAXSIZE ) then FS39_SMALLCOMP_MAXSIZE := 10^7; fi;

# a union of orbits of N (a list of points) on which N acts faithfully, or fail if it would have more than max points
FS39_FewOrbits := function( N, max )
    local orbs, X, G, o, H;
    orbs := ShallowCopy( Orbits( N, MovedPoints( N ) ) );
    SortBy( orbs, Length );
    X := []; G := Group( () );
    for o in orbs do
        if Size( G ) = Size( N ) then break; fi;
        if Length( X ) + Length( o ) > max then return fail; fi;
        H := Group( List( GeneratorsOfGroup( N ), g -> Permutation( g, Concatenation( X, o ) ) ), () );
        if Size( H ) > Size( G ) then X := Concatenation( X, o ); G := H; fi;
    od;
    if Size( G ) <> Size( N ) then Error( "FS39_FewOrbits: N does not act faithfully on its moved points" ); fi;
    return X;
end;

FS39_SmallComplementClasses := function( N, C )
    local X, phi, res, i, t;
    t := Runtime();
    if not FS39_SMALLCOMP or not IsPermGroup( N ) or NrMovedPoints( N ) <= FS39_SMALLCOMP_DEGREE or Size( N ) > FS39_SMALLCOMP_MAXSIZE then
        return ComplementClassesRepresentatives( N, C );
    fi;
    X := FS39_FewOrbits( N, Int( NrMovedPoints( N ) / 2 ) );
    if X = fail then return ComplementClassesRepresentatives( N, C ); fi;
    phi := ActionHomomorphism( N, X, OnPoints, "surjective" );
    if Size( Image( phi ) ) <> Size( N ) then Error( "FS39_SmallComplementClasses: the action on the orbits is not faithful" ); fi;
    SetKernelOfMultiplicativeGeneralMapping( phi, TrivialSubgroup( N ) );
    res := ComplementClassesRepresentatives( Image( phi ), Image( phi, C ) );
    res := List( res, K -> Subgroup( N, List( GeneratorsOfGroup( K ), k -> PreImagesRepresentative( phi, k ) ) ) );
    # (cheap checks: each is a complement of C in N)
    for i in res do
        if Size( i ) * Size( C ) <> Size( N ) or Size( ClosureGroup( C, GeneratorsOfGroup( i ) ) ) <> Size( N ) then
            Error( "FS39_SmallComplementClasses: not a complement" );
        fi;
    od;
    Info( InfoFusionSystems, 1, "small_complements.g: ", Length( res ), " classes of complements of C (order ", Size( C ), ") in N (order ", Size( N ),
          ") through ", Length( X ), " of the ", NrMovedPoints( N ), " points (", Runtime() - t, " ms)" );
    return res;
end;

if not IsBound( FS39_ComplementsThroughPPrimeCorePackage ) then FS39_ComplementsThroughPPrimeCorePackage := FS_ComplementsThroughPPrimeCore; fi;
MakeReadWriteGlobal( "FS_ComplementsThroughPPrimeCore" );
# as in the package (lib/closures.gi), only the last line is changed
FS_ComplementsThroughPPrimeCore := function( OK, R, nat, Kbar, p )
    local Ds, D, OD, Dt, N, C;
    if not FS39_SMALLCOMP then return FS39_ComplementsThroughPPrimeCorePackage( OK, R, nat, Kbar, p ); fi;
    Ds := Filtered( NormalSubgroups( Kbar ), X -> Size( X ) mod p <> 0 );
    D := Ds[ PositionMaximum( List( Ds, Size ) ) ];
    if Size( D ) = 1 then return ComplementClassesRepresentatives( OK, R ); fi;
    OD := PreImage( nat, D );
    Dt := ComplementClassesRepresentatives( OD, R );
    if Length( Dt ) <> 1 then Error( "FS_ComplementsThroughPPrimeCore: the complements of R in the preimage of O_p'(Kbar) are not conjugate" ); fi;
    Dt := Dt[1];
    N := Normalizer( OK, Dt );
    C := Intersection( N, R );
    if Size( N ) / Size( C ) <> Size( Kbar ) then Error( "FS_ComplementsThroughPPrimeCore: |N_OK(D) : C_R(D)| <> |Kbar|" ); fi;
    return FS39_SmallComplementClasses( N, C );
end;
MakeReadOnlyGlobal( "FS_ComplementsThroughPPrimeCore" );
