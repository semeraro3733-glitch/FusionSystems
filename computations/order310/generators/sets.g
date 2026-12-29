#############################################################################
##  sets.g   the sets G( a, b, k ) of all groups G with G/O_3(G) = H0 = SL2(3) (or A4: a = 0) whose chief factors in
##           E = O_3(G) are a times N (dimension 2), b times M (dimension 3), k times the trivial module
##  stored as codes in WORK/<H0>_<a>_<b>_<k>.txt; WORK (a directory) must be set before; run in this directory
##
Read( "ext.g" );;
LoadPackage( "grpconst", false );;
EXT_File := function( h, a, b, k ) return Concatenation( WORK, "/", h.name, "_", String( a ), "_", String( b ), "_", String( k ), ".txt" ); end;;
EXT_Order := function( h, a, b, k ) return Size( h.H ) * 3^( h.dimN * a + 3*b + k ); end;;
EXT_AppendLine := function( file, line )
    local o; o := OutputTextFile( file, true ); SetPrintFormattingStatus( o, false ); PrintTo( o, line, "\n" ); CloseStream( o );
end;;
# a cheap invariant of G: orders and abelian invariants of characteristic subgroups, class numbers of small sections
EXT_Fp := function( h, G )
    local E, S, l, f, Z, cl;
    S := SylowSubgroup( G, 3 ); E := PCore( G, 3 );
    f := function( U ) return [ Size( U ), AbelianInvariants( U ), Size( Center( U ) ), AbelianInvariants( Center( U ) ), Size( FrattiniSubgroup( U ) ) ]; end;
    l := [ f( E ), f( S ), f( DerivedSubgroup( G ) ), List( LowerCentralSeriesOfGroup( S ), Size ), List( UpperCentralSeriesOfGroup( S ), Size ),
           List( LowerCentralSeriesOfGroup( E ), Size ), List( UpperCentralSeriesOfGroup( E ), Size ), AbelianInvariants( G ),
           List( [ E, S ], U -> [ Size( Agemo( U, 3 ) ), Size( Omega( Center( U ), 3 ) ), Exponent( U ) ] ), f( Centralizer( E, DerivedSubgroup( E ) ) ), Size( Center( G ) ), AbelianInvariants( Center( G ) ) ];
    return l;
end;;
# finer: the classes of G inside E: orders and sizes
EXT_Fp2 := function( h, G )
    return Collected( List( ConjugacyClasses( G ), c -> [ Order( Representative( c ) ), Size( c ) ] ) );
end;;
# The minimal normal subgroups W of G inside E (as chief factors: 1, N, M): the submodules of Omega_1( Z( E ) ), which is a
# module for H0.  Returns a list of [ name, W ].
EXT_MinNormal := function( h, G )
    local E, O, pc, mats, M, res, B, b, nm;
    E := PCore( G, 3 ); O := Omega( Center( E ), 3 ); pc := Pcgs( O );
    mats := List( Pcgs( G ), g -> ImmutableMatrix( F3, List( pc, x -> ExponentsOfPcElement( pc, x^g ) ) * One( F3 ) ) );
    M := GModuleByMats( mats, F3 );
    res := [];
    for B in MTX.BasesMinimalSubmodules( M ) do
        if Length( B ) = 1 then nm := "1"; elif Length( B ) = 2 then nm := "N"; elif h.name = "13" then nm := "a"; else nm := "M"; fi;
        Add( res, [ nm, Subgroup( G, List( B, b -> PcElementByExponentsNC( pc, List( b, IntFFE ) ) ) ) ] );
    od;
    return res;
end;;
# the key of a pair ( G, W ); the canonical W has the smallest key.  1 before N before M (few extensions by N and M)
EXT_Key := function( h, G, nm, W )
    local q, H1;
    q := NaturalHomomorphismByNormalSubgroupNC( G, W ); H1 := Image( q );
    return [ EXT_KeyOrder( nm ), EXT_Fp( h, H1 ) ];
end;;
EXT_KeyOrder := nm -> Position( [ "M", "N", "1" ], nm );;
# is the kernel W0 (the last elements of the pcgs of G) of an extension a canonical one?
EXT_IsCanonical := function( h, G, nm )
    local pc, W0, d, l, k0, x, o0;
    pc := Pcgs( G ); d := 3; if nm = "1" then d := 1; elif nm = "N" then d := 2; fi;
    W0 := Subgroup( G, pc{[ Length( pc ) - d + 1 .. Length( pc ) ]} );
    l := EXT_MinNormal( h, G ); o0 := EXT_KeyOrder( nm );
    if ForAny( l, x -> EXT_KeyOrder( x[1] ) < o0 ) then return false; fi;
    l := Filtered( l, x -> x[1] = nm );
    if Length( l ) = 1 then return true; fi;
    k0 := EXT_Key( h, G, nm, W0 );
    for x in l do
        if x[2] <> W0 and EXT_Key( h, G, nm, x[2] ) < k0 then return false; fi;
    od;
    return true;
end;;
EXT_SETS := rec();;
EXT_Get := function( h, a, b, k )
    local key, f, l, n, s, res, m, G, src, X0, fps, fp, cnt, t, buckets, i, red, codes, x;
    if a < 0 or b < 0 or k < 0 then return []; fi;
    if a > 0 and h.name = "A4" then return []; fi;
    key := Concatenation( h.name, "_", String( a ), "_", String( b ), "_", String( k ) );
    if IsBound( EXT_SETS.( key ) ) then return EXT_SETS.( key ); fi;
    f := EXT_File( h, a, b, k ); n := EXT_Order( h, a, b, k );
    if IsExistingFile( f ) then
        s := InputTextFile( f ); l := SplitString( ReadAll( s ), "\n" ); CloseStream( s );
        res := List( Filtered( l, x -> Length( x ) > 0 ), x -> PcGroupCode( Int( x ), n ) );
        EXT_SETS.( key ) := res; return res;
    fi;
    if a + b + k = 0 then res := [ h.H ];
    else
        src := [];
        for m in h.mods do
            if m.name = "1" then src := Concatenation( src, List( EXT_Get( h, a, b, k-1 ), G -> [ G, m ] ) );
            elif m.name = "N" then src := Concatenation( src, List( EXT_Get( h, a-1, b, k ), G -> [ G, m ] ) );
            elif m.name = "M" then src := Concatenation( src, List( EXT_Get( h, a, b-1, k ), G -> [ G, m ] ) ); fi;
        od;
        t := Runtime(); buckets := rec( fps := [], num := [] ); cnt := 0; res := []; red := 0;
        for x in src do
            for X0 in EXT_All( h, x[1], x[2], true ) do
                cnt := cnt + 1;
                if not EXT_IsCanonical( h, X0, x[2].name ) then continue; fi;
                Add( res, X0 );
                fp := [ EXT_Fp( h, X0 ), EXT_Fp2( h, X0 ) ];
                i := PositionSorted( buckets.fps, fp );
                if i <= Length( buckets.fps ) and buckets.fps[i] = fp then buckets.num[i] := buckets.num[i] + 1;
                else Add( buckets.fps, fp, i ); Add( buckets.num, 1, i ); fi;
            od;
        od;
        Print( "#I ", key, ": sources ", Length( src ), ", extensions ", cnt, ", canonical ", Length( res ), ", fingerprints ", Length( buckets.fps ), ", time ", Runtime() - t, "\n" );
    fi;
    for G in res do EXT_AppendLine( f, String( CodePcGroup( G ) ) ); od;
    EXT_SETS.( key ) := res;
    return res;
end;;
