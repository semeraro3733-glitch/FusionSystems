#############################################################################
##  orb.g   the orbits of Aut(D) on the data ( alpha, beta, zeta ):  alpha <> 0, beta in Hom( D, GF(3) ),
##          zeta in Omega_1( Z( D ) ) (or absent) with alpha( zeta ) = beta( zeta ) = 0
##
# the generators of Aut( D ) as pairs [ matrix on D/Phi(D), matrix on Omega_1(Z(D)) ]
GEN_AutData := function( D )
    local Phi, pc, OZ, pz, a, auts, one, res, f, r;
    Phi := FrattiniSubgroup( D ); pc := ModuloPcgs( D, Phi );
    OZ := Omega( Center( D ), 3 ); pz := Pcgs( OZ );
    if Size( Phi ) = 1 then
        res := List( GeneratorsOfGroup( GL( Length( pc ), 3 ) ), m -> [ m, m ] );      # pz = pc = Pcgs( D )
        return rec( pc := pc, OZ := OZ, pz := pz, gens := res );
    fi;
    a := AutomorphismGroupPGroup( D );
    auts := Concatenation( a.glAutos, a.agAutos );
    res := Set( List( auts, f -> [ FS38_FrattiniMatrix( pc, g -> ImagesRepresentative( f, g ) ),
              ImmutableMatrix( GF( 3 ), List( pz, g -> ExponentsOfPcElement( pz, ImagesRepresentative( f, g ) ) * One( GF( 3 ) ) ) ) ] ) );
    return rec( pc := pc, OZ := OZ, pz := pz, gens := Filtered( res, x -> not ( IsOne( x[1] ) and IsOne( x[2] ) ) ) );
end;;

# orbits and stabilisers: gens = list of any objects acting by act( pt, g ), mult( g, h ), inv( g ); returns [ [ rep, stabgens ], ... ]
# (Schreier generators, thinned out by RED)
GEN_OrbStab := function( pts, gens, act, mult, one, red )
    local seen, res, p, orb, tr, i, g, q, k, st, s, inv;
    seen := []; res := [];
    for p in pts do
        if p in seen then continue; fi;
        orb := [ p ]; tr := [ one ]; AddSet( seen, p ); st := []; i := 1;
        while i <= Length( orb ) do
            for g in gens do
                q := act( orb[i], g );
                k := Position( orb, q );
                if k = fail then
                    Add( orb, q ); Add( tr, mult( tr[i], g ) ); AddSet( seen, q );
                else
                    s := mult( mult( tr[i], g ), List( tr[k], x -> x^-1 ) );
                    if s <> one then AddSet( st, s ); fi;
                fi;
            od;
            i := i + 1;
        od;
        Add( res, [ p, red( st ), Length( orb ) ] );
    od;
    return res;
end;;
