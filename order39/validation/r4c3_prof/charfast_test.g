plist := GRPS39_CLASS_MATRIX[4][3];
FS39_CFRec := [];
FS39_CFOrig := FS39_EC_CharListOrig;
FS39_EC_CharListOrig := function( Y ) Add( FS39_CFRec, Y ); return FS39_CFOrig( Y ); end;
FS39_CFTest := function( ks, nmax )
    local k, x, desc, n, i, S, Ss, Xs, Y, t, t1, t2, t3, t4, L1, L2, bad, cs, P1, P2;
    bad := 0; t1 := 0; t2 := 0; t3 := 0; t4 := 0; Ss := []; Xs := [];
    for k in ks do
        x := plist[k];
        desc := FS39_ParentDescendants( x );
        n := Minimum( nmax, Length( desc ) );
        for i in [ 1 .. n ] do
            S := PcGroupCode( FS39_DescCode( desc[i] ), FS39_ORDER );
            FS39_CFRec := [];
            FS38_Cheap( S );
            Append( Xs, FS39_CFRec ); Add( Ss, S );
        od;
    od;
    Print( Length( Xs ), " CharList arguments (", Number( Xs, Y -> Size( Y ) = 3^9 ), " of order 3^9), ", Length( Ss ), " groups\n" );
    # fresh copies (no stored attributes) for a fair timing: the same subgroups made again from generators
    Xs := List( Xs, Y -> Subgroup( Parent( Y ), GeneratorsOfGroup( Y ) ) );
    for Y in Xs do
        t := Runtime(); L1 := FS39_CFOrig( Y ); t1 := t1 + Runtime() - t;
    od;
    Xs := List( Xs, Y -> Subgroup( Parent( Y ), GeneratorsOfGroup( Y ) ) );
    for Y in Xs do
        t := Runtime(); L2 := FS39_CharListFast( Y ); t2 := t2 + Runtime() - t;
    od;
    # equality of the lists (the same subgroups in the same order), on fresh copies again
    for Y in List( Xs, Y -> Subgroup( Parent( Y ), GeneratorsOfGroup( Y ) ) ) do
        L1 := FS39_CFOrig( Y ); L2 := FS39_CharListFast( Y );
        if L1 <> L2 then bad := bad + 1; fi;
    od;
    Print( "CharList: orig ", t1, " ms, fast ", t2, " ms, lists different: ", bad, "\n" );
    bad := 0;
    for S in Ss do
        S := Group( GeneratorsOfGroup( S ) );     # a fresh copy of S as a pc group
        cs := FS39_CFOrig( S );
        t := Runtime(); P1 := FS38_CharListPlus( S, cs ); t3 := t3 + Runtime() - t;
    od;
    for S in Ss do
        S := Group( GeneratorsOfGroup( S ) );
        cs := FS39_CFOrig( S );
        t := Runtime(); P2 := FS39_CharListPlusFast( S, cs ); t4 := t4 + Runtime() - t;
    od;
    for S in Ss do
        S := Group( GeneratorsOfGroup( S ) );
        cs := FS39_CFOrig( S );
        if FS38_CharListPlus( S, cs ) <> FS39_CharListPlusFast( S, cs ) then bad := bad + 1; fi;
    od;
    Print( "CharListPlus: orig ", t3, " ms, fast ", t4, " ms, lists different: ", bad, "\n" );
end;
