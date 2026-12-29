#############################################################################
##  cyclicext.g   all groups N with a normal subgroup T, |N:T| = 3, such that N moves a given subgroup U of T (not N-invariant), up to conjugacy in Out( T )
##
##  CE_All( T, U ): list of records rec( N, T, U, b ): N = < b, T > with b^3 = t0, b acts on T as beta, for representatives beta T of the classes
##  of elements of order 3 of Out( T ) that do not normalise the Inn( T )-orbit of U, and all t0 (|Z(T)^beta| choices)
##
CE_Group := function( T, beta, t0 )
    local pc, n, F, g, coll, w, i, j, G, h;
    pc := Pcgs( T ); n := Length( pc ); F := FreeGroup( IsSyllableWordsFamily, n + 1 ); g := GeneratorsOfGroup( F );
    w := x -> Product( [ 1 .. n ], i -> g[i+1]^ExponentOfPcElement( pc, x, i ), One( F ) );
    coll := SingleCollector( F, List( [ 1 .. n + 1 ], i -> 3 ) );
    SetPower( coll, 1, w( t0 ) );
    for j in [ 1 .. n ] do SetPower( coll, j + 1, w( pc[j]^3 ) ); SetConjugate( coll, j + 1, 1, w( ImagesRepresentative( beta, pc[j] ) ) ); od;
    for i in [ 1 .. n ] do for j in [ i + 1 .. n ] do SetConjugate( coll, j + 1, i + 1, w( pc[j]^pc[i] ) ); od; od;
    G := GroupByRws( coll );      # with the check of consistency
    if Size( G ) <> 3^( n + 1 ) then Error( "CE_Group" ); fi;
    return G;
end;;
CE_All := function( T, U )
    local A, nice, P, I, q, O, res, cl, o, beta, t0, Z, inn, z, N, pc, emb, b3, Uorb, moved, cnt;
    A := AutomorphismGroup( T ); nice := NiceMonomorphism( A ); P := Image( nice );
    I := Subgroup( P, List( GeneratorsOfGroup( T ), t -> ImagesRepresentative( nice, ConjugatorAutomorphismNC( T, t ) ) ) );
    q := NaturalHomomorphismByNormalSubgroup( P, I ); O := Image( q ); Z := Center( T ); res := []; cnt := rec( classes := 0, moved := 0, obstructed := 0 );
    Uorb := AsSet( List( ConjugacyClassSubgroups( T, U ), AsSet ) );
    for cl in ConjugacyClasses( O ) do
        o := Representative( cl ); if Order( o ) <> 3 then continue; fi; cnt.classes := cnt.classes + 1;
        beta := PreImagesRepresentative( nice, PreImagesRepresentative( q, o ) );
        moved := not AsSet( Image( beta, U ) ) in Uorb;
        if not moved then continue; fi; cnt.moved := cnt.moved + 1;
        b3 := beta^3;
        t0 := RepresentativeAction( T, AsList( Pcgs( T ) ), List( Pcgs( T ), x -> ImagesRepresentative( b3, x ) ), OnTuples );
        if t0 = fail then Error( "CE_All: beta^3 is not inner" ); fi;
        # t0 may be changed by Z( T ); t0^beta = t0 is needed
        z := First( AsList( Z ), z -> ImagesRepresentative( beta, t0 * z ) = t0 * z );
        if z = fail then cnt.obstructed := cnt.obstructed + 1; continue; fi;
        t0 := t0 * z;
        for z in Filtered( AsList( Z ), z -> ImagesRepresentative( beta, z ) = z ) do
            N := CE_Group( T, beta, t0 * z ); pc := Pcgs( N );
            emb := GroupHomomorphismByImagesNC( T, N, AsList( Pcgs( T ) ), pc{[ 2 .. Length( pc ) ]} );
            Add( res, rec( N := N, T := Image( emb ), U := Image( emb, U ), emb := emb, b := pc[1] ) );
        od;
    od;
    Print( "#I CE_All: |Out| = ", Size( O ), ", ", cnt, ", groups ", Length( res ), "\n" );
    return res;
end;;
