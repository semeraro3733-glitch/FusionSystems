plist := GRPS39_CLASS_MATRIX[4][3];
FS39_ACRec := [];
FS39_ACOrig := FS39_EC_AutOrig;
FS39_EC_AutOrig := function( arg )
    local t, a, E;
    E := arg[1];
    t := Runtime(); a := CallFuncList( FS39_ACOrig, arg ); t := Runtime() - t;
    Add( FS39_ACRec, [ Size( E ), RankPGroup( E ), IsAbelian( E ), Size( Center( E ) ), Size( DerivedSubgroup( E ) ), a.size, a.size = 3^LogInt( a.size, 3 ), t ] );
    return a;
end;
FS39_ACTest := function( ks, nmax )
    local k, x, desc, n, i, S, r;
    for k in ks do
        x := plist[k];
        desc := FS39_ParentDescendants( x );
        n := Minimum( nmax, Length( desc ) );
        for i in [ 1 .. n ] do
            S := PcGroupCode( FS39_DescCode( desc[i] ), FS39_ORDER );
            FS39_ACRec := [];
            r := FS38_Cheap( S );
            Print( "p", k, " ", i, " ", r.status, " ", List( FS39_ACRec, e -> [ e[1], e[2], e[3], e[4], e[5], Collected( Factors( e[6] ) ), e[8] ] ), "\n" );
        od;
    od;
end;
