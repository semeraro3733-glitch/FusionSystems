#############################################################################
##  sets13.g   the sets G13( m, k ) of all groups G with G/O_3(G) = 13:3 whose chief factors in E = O_3(G) are m modules of
##             dimension 3 (types a, b, c, d) and k trivial ones;  files WORK/13_<m>_<k>.txt, one code per line.
##  Needs sets.g (EXT_Setup, EXT_All, EXT_Fp, EXT_Fp2, EXT_MinNormal, EXT_AppendLine).
##
EXT13_File := function( m, k ) return Concatenation( WORK, "/13_", String( m ), "_", String( k ), ".txt" ); end;;
# one module of each Aut(G)-orbit on the four types
EXT13_Types := function( h, G )
    local A, mods, left, res, x, a, q, orb, i;
    A := AutomorphismGroup( G ); mods := Filtered( h.mods, x -> x.dim = 3 ); left := List( mods, x -> x.name ); res := [];
    while Length( left ) > 0 do
        orb := [ left[1] ]; Add( res, First( mods, x -> x.name = left[1] ) ); i := 1;
        while i <= Length( orb ) do
            for a in GeneratorsOfGroup( A ) do
                q := EXT_Twist( h, G, First( mods, x -> x.name = orb[i] ), a );
                x := First( mods, y -> MTX.IsomorphismModules( GModuleByMats( q, F3 ), EXT_Module( h, G, y ) ) <> fail );
                if x = fail then Error( "EXT13_Types" ); fi;
                if not x.name in orb then Add( orb, x.name ); fi;
            od;
            i := i + 1;
        od;
        left := Difference( left, orb );
    od;
    return res;
end;;
EXT13_SETS := rec();;
EXT13_Get := function( h, m, k )
    local key, f, n, s, l, res, src, G, x, X0, cnt, t, fps, fp, reps, i, L;
    if m < 0 or k < 0 then return []; fi;
    key := Concatenation( "13_", String( m ), "_", String( k ) );
    if IsBound( EXT13_SETS.( key ) ) then return EXT13_SETS.( key ); fi;
    f := EXT13_File( m, k ); n := 39 * 3^( 3*m + k );
    if IsExistingFile( f ) then
        s := InputTextFile( f ); l := SplitString( ReadAll( s ), "\n" ); CloseStream( s );
        res := List( Filtered( l, x -> Length( x ) > 0 ), x -> PcGroupCode( Int( x ), n ) );
        EXT13_SETS.( key ) := res; return res;
    fi;
    if m + k = 0 then res := [ h.H ];
    else
        src := [];
        for G in EXT13_Get( h, m, k-1 ) do Add( src, [ G, First( h.mods, x -> x.dim = 1 ) ] ); od;
        for G in EXT13_Get( h, m-1, k ) do for x in EXT13_Types( h, G ) do Add( src, [ G, x ] ); od; od;
        t := Runtime(); cnt := 0; fps := []; reps := [];
        for x in src do
            for X0 in EXT_All( h, x[1], x[2], true ) do
                cnt := cnt + 1;
                fp := [ EXT_Fp( h, X0 ), EXT_Fp2( h, X0 ) ];
                i := PositionSorted( fps, fp );
                if i <= Length( fps ) and fps[i] = fp then Add( reps[i], X0 ); else Add( fps, fp, i ); Add( reps, [ X0 ], i ); fi;
            od;
        od;
        # isomorphism test inside the classes of equal fingerprints (small sets only; otherwise all are kept)
        res := []; L := 0;
        for l in reps do
            s := [];
            for X0 in l do
                if m + k > 3 or not ForAny( s, y -> IsomorphismGroups( y, X0 ) <> fail ) then Add( s, X0 ); else L := L + 1; fi;
            od;
            Append( res, s );
        od;
        Print( "#I ", key, ": sources ", Length( src ), ", extensions ", cnt, ", fingerprints ", Length( fps ), ", removed as isomorphic ", L, ", left ", Length( res ), ", time ", Runtime() - t, "\n" );
    fi;
    for G in res do EXT_AppendLine( f, String( CodePcGroup( G ) ) ); od;
    EXT13_SETS.( key ) := res;
    return res;
end;;
