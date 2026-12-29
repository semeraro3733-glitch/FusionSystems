#############################################################################
##  extb.g   groups S = E.T with |T| = 9 or 27, T a Sylow 3-subgroup of H0, E = O_3(G), G/E = H0 (H0 perfect or L_2(8):3 or 2^{1+6}_-:9):
##           G is replaced by its subgroup G_B = E.B, B = N_{H0}( T ), a solvable group; all G_B are found by successive extensions with the
##           restrictions of the irreducible GF(3) H0-modules (all classes of H^2( G_B, M ), so the list of the S may be too large, never too small)
##
##  G_B is a pc group; the first h.L elements of its pcgs map onto the pcgs of B, the others generate E.
##
F3 := GF( 3 );;
SetInfoLevel( InfoWarning, 0 );;
# H0: permutation group; mods: list of [ name, list of matrices for GeneratorsOfGroup( H0 ) ]
XB_Setup := function( name, H0, mods )
    local T, B, iso, Bp, pc, h, m, hom, G;
    T := SylowSubgroup( H0, 3 ); B := Normalizer( H0, T ); iso := IsomorphismPcGroup( B ); Bp := Image( iso );
    # a pcgs with 3-elements last (not needed, only the position of B is used)
    pc := Pcgs( Bp );
    h := rec( name := name, H0 := H0, H := Bp, L := Length( pc ), mods := [], T := Image( iso, T ) );
    Add( h.mods, rec( name := "1", dim := 1, mats := List( pc, x -> IdentityMat( 1, F3 ) ) ) );
    for m in mods do
        G := Group( m[2] ); hom := GroupHomomorphismByImages( H0, G, GeneratorsOfGroup( H0 ), m[2] );
        if hom = fail then Error( "XB_Setup: no homomorphism for ", m[1] ); fi;
        Add( h.mods, rec( name := m[1], dim := Length( m[2][1] ), mats := List( pc, x -> ImmutableMatrix( F3, Image( hom, PreImagesRepresentative( iso, x ) ) ) ) ) );
    od;
    h.sets := rec(); return h;
end;;
XB_Module := function( h, G, m )
    local one; one := IdentityMat( m.dim, F3 );
    return GModuleByMats( Concatenation( m.mats, List( [ h.L + 1 .. Length( Pcgs( G ) ) ], i -> one ) ), F3 );
end;;
XB_Rep := function( pc, mats, g )
    local e, r, i; e := ExponentsOfPcElement( pc, g ); r := mats[1]^0;
    for i in [ 1 .. Length( e ) ] do if e[i] <> 0 then r := r * mats[i]^e[i]; fi; od; return r;
end;;
XB_E := function( h, G ) return Subgroup( G, Pcgs( G ){[ h.L + 1 .. Length( Pcgs( G ) ) ]} ); end;;
# compatible pairs from those generators of Aut( G ) that fix E and the module; the pair ( 1, -1 )
XB_Pairs := function( h, G, m )
    local A, M, D, a, X, tw, elts, pc, EE1, ok;
    A := AutomorphismGroup( G ); M := XB_Module( h, G, m ); D := DirectProduct( A, GL( m.dim, 3 ) ); elts := []; pc := Pcgs( G ); EE1 := XB_E( h, G );
    for a in GeneratorsOfGroup( A ) do
        if not ForAll( GeneratorsOfGroup( EE1 ), g -> ImagesRepresentative( a, g ) in EE1 ) then continue; fi;
        tw := List( pc, g -> XB_Rep( pc, M.generators, ImagesRepresentative( a, g ) ) );
        X := MTX.IsomorphismModules( M, GModuleByMats( tw, F3 ) );
        if X = fail then continue; fi;
        X := ImmutableMatrix( F3, X );
        if not ForAll( [ 1 .. Length( tw ) ], i -> X^-1 * M.generators[i] * X = tw[i] ) then
            X := ImmutableMatrix( F3, X^-1 );
            if not ForAll( [ 1 .. Length( tw ) ], i -> X^-1 * M.generators[i] * X = tw[i] ) then Error( "XB_Pairs: convention" ); fi;
        fi;
        Add( elts, DirectProductElement( [ a, X ] ) );
    od;
    Add( elts, DirectProductElement( [ One( A ), ImmutableMatrix( F3, - IdentityMat( m.dim, F3 ) ) ] ) );
    return Subgroup( D, elts );
end;;
XB_Om := function( Z ) if Size( Z ) = 1 or not IsPGroup( Z ) or PrimePGroup( Z ) <> 3 then return 0; fi; return Size( Omega( Z, 3 ) ); end;;
XB_Fp := function( h, G )
    local E1, S, f, l;
    E1 := XB_E( h, G ); S := SylowSubgroup( G, 3 );
    f := function( U ) return [ Size( U ), AbelianInvariants( U ), Size( Center( U ) ), AbelianInvariants( Center( U ) ), Size( FrattiniSubgroup( U ) ), XB_Om( Center( U ) ) ]; end;
    l := [ f( E1 ), f( S ), List( LowerCentralSeriesOfGroup( S ), Size ), List( UpperCentralSeriesOfGroup( S ), Size ), List( UpperCentralSeriesOfGroup( E1 ), Size ), AbelianInvariants( G ), f( DerivedSubgroup( G ) ),
           Collected( List( ConjugacyClasses( G ), c -> [ Order( Representative( c ) ), Size( c ), Representative( c ) in E1 ] ) ) ];
    return l;
end;;
# all G_B with the multiset ms (list of multiplicities for h.mods)
XB_Get := function( h, ms )
    local key, i, res, src, G, M, x, cnt, t, ex, y, P, ms2, fps, fp;
    key := JoinStringsWithSeparator( List( ms, String ), "_" );
    if IsBound( h.sets.( key ) ) then return h.sets.( key ); fi;
    if Sum( ms ) = 0 then res := [ h.H ];
    else
        t := Runtime(); res := []; cnt := 0; fps := [];
        for i in [ 1 .. Length( ms ) ] do
            if ms[i] = 0 then continue; fi;
            ms2 := ShallowCopy( ms ); ms2[i] := ms2[i] - 1;
            for G in XB_Get( h, ms2 ) do
                M := XB_Module( h, G, h.mods[i] ); P := XB_Pairs( h, G, h.mods[i] );
                ex := ExtensionRepresentatives( G, M, P );
                for y in ex do cnt := cnt + 1; Add( res, y ); od;
            od;
        od;
        # isomorphic copies are removed only when the fingerprints agree and an isomorphism is found quickly (SmallGroup sizes)
        fps := []; ex := [];
        for y in res do
            fp := XB_Fp( h, y ); i := Position( fps, fp );
            if i = fail then Add( fps, fp ); Add( ex, [ y ] ); else Add( ex[i], y ); fi;
        od;
        Print( "#I ", h.name, " ", key, ": extensions ", cnt, ", fingerprints ", Length( fps ), " ", Collected( List( ex, Length ) ), ", time ", Runtime() - t, "\n" );
        if IsBound( XB_REDUCE ) and XB_REDUCE = true then res := Concatenation( List( ex, l -> XB_Reduce( h, l ) ) ); fi;
    fi;
    h.sets.( key ) := res; return res;
end;;
# removes isomorphic groups from a list with equal fingerprints (random isomorphism search via standard methods; only for short lists)
XB_Reduce := function( h, l )
    local r, y, z, new;
    r := [];
    for y in l do
        new := true;
        for z in r do if IsomorphismGroups( z, y ) <> fail then new := false; break; fi; od;
        if new then Add( r, y ); fi;
    od;
    return r;
end;;
XB_Blow := function( mats ) local B; B := Basis( GF( 9 ), [ Z(9)^0, Z(9) ] ); return List( mats, m -> BlownUpMat( B, m ) ); end;;
XB_Sym2 := function( m )     # the action on S^2 of a 2-dimensional module: basis xx, xy, yy
    local a, b, c, d; a := m[1][1]; b := m[1][2]; c := m[2][1]; d := m[2][2];
    return [ [ a^2, 2*a*b, b^2 ], [ a*c, a*d + b*c, b*d ], [ c^2, 2*c*d, d^2 ] ];
end;;
