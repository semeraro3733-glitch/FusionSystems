#############################################################################
##  xb2.g   the sets of the groups G_B = E.B (see extb.g) by canonical augmentation: a trivial chief factor at the bottom is preferred.
##          Condition (checked in XB2_Check): B has no fixed points <> 0 on the non-trivial modules; then for every central subgroup W of order 3
##          of G_B inside E the quotient G_B/W belongs to the set with one trivial factor less.
##
Read( "extb.g" );;
XB2_Check := function( h )
    local m, f, r;
    for m in h.mods do
        if m.name = "1" then continue; fi;
        # B-composition factors of the socle: no trivial submodule
        r := BaseSteinitzVectors;  f := IdentityMat( m.dim, F3 );
        r := Concatenation( List( m.mats, x -> TransposedMat( x - f ) ) );
        if RankMat( r ) < m.dim then Print( "#W module ", m.name, " has fixed points under B: ", m.dim - RankMat( r ), "\n" ); return false; fi;
    od;
    return true;
end;;
XB2_Fp1 := function( h, S, E1, W )      # cheap invariants of S/W, E1/W
    local q, S1, E2, f;
    q := NaturalHomomorphismByNormalSubgroupNC( S, W ); S1 := Image( q ); E2 := Image( q, E1 );
    f := function( U ) return [ AbelianInvariants( U ), AbelianInvariants( Center( U ) ), Size( FrattiniSubgroup( U ) ) ]; end;
    return [ f( E2 ), f( S1 ), List( LowerCentralSeriesOfGroup( S1 ), Size ), List( UpperCentralSeriesOfGroup( S1 ), Size ), List( UpperCentralSeriesOfGroup( E2 ), Size ) ];
end;;
XB2_Fp2 := function( h, G, E1, W )
    local q, G1, E2;
    q := NaturalHomomorphismByNormalSubgroupNC( G, W ); G1 := Image( q ); E2 := Image( q, E1 );
    return Collected( List( ConjugacyClasses( G1 ), c -> [ Order( Representative( c ) ), Size( c ), Representative( c ) in E2 ] ) );
end;;
XB2_Central := function( h, G, E1 )     # the central subgroups of order 3 of G in E1
    local Z, O;
    Z := Intersection( Center( G ), E1 ); if Size( Z ) = 1 then return []; fi;
    O := Omega( Z, 3 ); if Size( O ) = 3 then return [ O ]; fi;
    return List( Subspaces( GF(3)^Length( Pcgs( O ) ), 1 ), U -> Subgroup( G, [ PcElementByExponentsNC( Pcgs( O ), List( BasisVectors( Basis( U ) )[1], IntFFE ) ) ] ) );
end;;
XB2_IsCanonical := function( h, G, name )
    local pc, E1, W0, l, S, k0, ties, W, k;
    pc := Pcgs( G ); E1 := XB_E( h, G ); l := XB2_Central( h, G, E1 );
    if name <> "1" then return Length( l ) = 0; fi;
    if Length( l ) = 1 then return true; fi;
    W0 := Subgroup( G, [ pc[ Length( pc ) ] ] ); S := SylowSubgroup( G, 3 ); k0 := XB2_Fp1( h, S, E1, W0 ); ties := [];
    for W in l do if W <> W0 then k := XB2_Fp1( h, S, E1, W ); if k < k0 then return false; elif k = k0 then Add( ties, W ); fi; fi; od;
    if Length( ties ) = 0 then return true; fi;
    k0 := XB2_Fp2( h, G, E1, W0 );
    for W in ties do if XB2_Fp2( h, G, E1, W ) < k0 then return false; fi; od;
    return true;
end;;
# all G_B with the multiset ms; stored as codes in WORK/<name>_<ms>.txt
XB2_File := function( h, ms ) return Concatenation( WORK, "/", h.name, "_", JoinStringsWithSeparator( List( ms, String ), "_" ), ".txt" ); end;;
XB2_Get := function( h, ms )
    local key, i, res, G, M, cnt, t, y, P, ms2, fps, fp, f, n, s, l;
    key := JoinStringsWithSeparator( List( ms, String ), "_" );
    if IsBound( h.sets.( key ) ) then return h.sets.( key ); fi;
    f := XB2_File( h, ms ); n := Size( h.H ) * 3^( Sum( [ 1 .. Length( ms ) ], i -> ms[i] * h.mods[i].dim ) );
    if Sum( ms ) > 0 and IsExistingFile( f ) then
        s := InputTextFile( f ); l := SplitString( ReadAll( s ), "\n" ); CloseStream( s ); res := List( Filtered( l, x -> Length( x ) > 0 ), x -> PcGroupCode( Int( x ), n ) );
        h.sets.( key ) := res; return res;
    fi;
    if Sum( ms ) = 0 then res := [ h.H ];
    else
        for i in [ 1 .. Length( ms ) ] do if ms[i] > 0 then ms2 := ShallowCopy( ms ); ms2[i] := ms2[i] - 1; XB2_Get( h, ms2 ); fi; od;
        t := Runtime(); res := []; cnt := 0; fps := [];
        for i in [ 1 .. Length( ms ) ] do
            if ms[i] = 0 then continue; fi;
            ms2 := ShallowCopy( ms ); ms2[i] := ms2[i] - 1;
            for G in XB2_Get( h, ms2 ) do
                M := XB_Module( h, G, h.mods[i] ); P := XB_Pairs( h, G, h.mods[i] );
                for y in ExtensionRepresentatives( G, M, P ) do cnt := cnt + 1; if XB2_IsCanonical( h, y, h.mods[i].name ) then Add( res, y ); fi; od;
            od;
        od;
        for y in res do AddSet( fps, XB_Fp( h, y ) ); od;
        Print( "#I ", h.name, " ", key, ": extensions ", cnt, ", canonical ", Length( res ), ", fingerprints ", Length( fps ), ", time ", Runtime() - t, "\n" );
        for y in res do n := OutputTextFile( f, true ); SetPrintFormattingStatus( n, false ); PrintTo( n, String( CodePcGroup( y ) ), "\n" ); CloseStream( n ); od;
        # read them back, so that the first h.L elements of the pcgs belong to B in every run
    fi;
    h.sets.( key ) := res; return res;
end;;

# the setup of B and the modules is stored, because the stored sets refer to the pcgs of B
XB2_Setup := function( name, H0, mods )
    local f, h, x, m, o, H;
    f := Concatenation( WORK, "/", name, ".setup" );
    if not IsExistingFile( f ) then
        h := XB_Setup( name, H0, mods );
        x := rec( name := name, size := Size( h.H ), code := CodePcGroup( h.H ), L := h.L, mods := List( h.mods, m -> [ m.name, m.dim, List( m.mats, a -> List( a, r -> List( r, IntFFE ) ) ) ] ) );
        # check: the code belongs to the pcgs used for the matrices
        if h.L <> Length( Pcgs( PcGroupCode( x.code, x.size ) ) ) then Error( "XB2_Setup" ); fi;
        o := OutputTextFile( f, false ); SetPrintFormattingStatus( o, false ); PrintTo( o, "XB_STORED := ", x, ";\n" ); CloseStream( o );
    fi;
    Read( f ); x := ValueGlobal( "XB_STORED" ); H := PcGroupCode( x.code, x.size );
    h := rec( name := name, H0 := H0, H := H, L := x.L, T := SylowSubgroup( H, 3 ), sets := rec(), mods := List( x.mods, m -> rec( name := m[1], dim := m[2], mats := List( m[3], a -> ImmutableMatrix( F3, a * One( F3 ) ) ) ) ) );
    for m in h.mods do
        if GroupHomomorphismByImages( H, Group( Concatenation( m.mats, [ IdentityMat( m.dim, F3 ) ] ) ), Pcgs( H ), m.mats ) = fail then Error( "XB2_Setup: module ", m.name ); fi;
    od;
    return h;
end;;
