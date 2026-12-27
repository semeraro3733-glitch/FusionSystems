plist := GRPS39_CLASS_MATRIX[4][3];
FS39_AIRec := [];
FS39_AIOrig := FS39_EC_AutOrig;
FS39_EC_AutOrig := function( arg ) Add( FS39_AIRec, arg[1] ); return CallFuncList( FS39_AIOrig, arg ); end;
FS39_AITest := function( ks, nmax )
    local k, x, desc, n, i, S, Es, E, F, init, seed, t, a, tot, sizes;
    Es := [];
    for k in ks do
        x := plist[k];
        desc := FS39_ParentDescendants( x );
        n := Minimum( nmax, Length( desc ) );
        for i in [ 1 .. n ] do
            S := PcGroupCode( FS39_DescCode( desc[i] ), FS39_ORDER );
            FS39_AIRec := [];
            FS38_Cheap( S );
            Append( Es, FS39_AIRec );
        od;
    od;
    Print( Length( Es ), " candidates with Aut(E)\n" );
    for init in [ "default", "Char", "Full", "Jenn" ] do
        tot := 0; sizes := [];
        for seed in [ 1 .. 2 ] do
            Reset( GlobalMersenneTwister, seed ); Reset( GlobalRandomSource, seed );
            for E in Es do
                F := PcGroupCode( CodePcGroup( Image( IsomorphismPcGroup( E ) ) ), Size( E ) );   # a fresh copy without attributes
                t := Runtime();
                if init = "default" then a := FS39_AIOrig( F ); else a := FS39_AIOrig( F, init ); fi;
                tot := tot + Runtime() - t;
                Add( sizes, a.size );
            od;
        od;
        Print( init, ": ", tot, " ms for ", 2 * Length( Es ), " computations; sizes ", Collected( sizes ), "\n" );
    od;
end;
