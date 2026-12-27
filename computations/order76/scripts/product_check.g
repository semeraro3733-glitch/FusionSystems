#############################################################################
##
##  product_check.g   The products F_1 x F_2 of the 13 saturated fusion
##                    systems with O_7(F_i) = 1 and O^7(F_i) = F_i on
##                    7^{1+2}_+ (Ruiz-Viruel; here the output of the
##                    pipeline for the order 7^3, validation/7_3) as fusion
##                    systems on 7^{1+2}_+ x 7^{1+2}_+ = SmallGroup(7^6,262),
##                    and their comparison with the Stage 2 list of this
##                    group: each of the 91 products (unordered pairs) is
##                    saturated with O_7 = 1 and O^7 = F, and the multiset of
##                    their signatures must be contained in that of the list.
##
##  usage: gap -l ";<repo>/gap" product_check.g -c 'FS76_ProductCheckFromFile(); QUIT;'
##         (FS76_ProductSignatures() computes the products and writes
##         validation/7_6/product_signatures.g; FS76_ProductCheck() does both in one run)
##
LoadPackage( "FusionSystems", false );
if not IsBound( FS76_ORDER ) then Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order76/scripts/common.g" ) ); fi;
Read( Concatenation( FS76_REPO, "/order76/scripts/compare_ps.g" ) );

# the signatures of the 91 products, computed once and kept in
# validation/7_6/product_signatures.g (the saturation tests take most of the time)
FS76_ProductSignatures := function()
    local X, L, Fs, S, e, A, B, iso, FA, FB, i, j, F, d, sig, sigs, ok, ids, bad, t, f, descs;
    f := FS76_Path( "validation/7_6/product_signatures.g" );
    if IsExistingFile( f ) then
        Read( f );
        return ValueGlobal( "FS76_PRODUCT_SIGNATURES" );
    fi;
    t := Runtime();
    Read( Concatenation( FS76_REPO, "/order76/validation/7_3/data/systems/3.g" ) );
    L := ValueGlobal( "FS76_SYSTEMS_3" );
    X := SmallGroup( 7^3, 3 );
    Fs := List( L, r -> FS76_SystemFromData( X, r.data ) );
    S := Image( IsomorphismPcGroup( DirectProduct( X, X ) ) );
    e := DirectFactorsOfGroup( S );
    if Length( e ) <> 2 or ForAny( e, U -> Size( U ) <> 7^3 ) then Error( "direct factors" ); fi;
    A := e[1]; B := e[2];
    iso := List( [ A, B ], U -> IsomorphismGroups( X, U ) );
    FA := List( Fs, F -> FS_TransportFusionSystem( F, iso[1] ) );
    FB := List( Fs, F -> FS_TransportFusionSystem( F, iso[2] ) );
    ids := FS76_LibraryNumbers( S );
    sigs := []; descs := []; bad := 0;
    for i in [ 1 .. Length( Fs ) ] do
        for j in [ i .. Length( Fs ) ] do
            F := FS76_ProductSystem( S, A, B, FA[i], FB[j] );
            if not ( IsSaturated( F ) and IsOpFTrivial( F ) and IsPPerfectFusionSystem( F ) ) then
                Print( "the product ", i, " x ", j, " is not saturated with O_7 = 1 and O^7 = F\n" ); bad := bad + 1; continue;
            fi;
            d := FS76_Describe( F );
            Add( sigs, [ i, j, [ d.OutFS, SortedList( List( d.ess, x -> [ x.order, x.OutFE ] ) ) ] ] );
            Add( descs, FS76_DescLine( d ) );
            Print( "product ", i, " x ", j, ": ", sigs[ Length( sigs ) ][3], " (", Runtime() - t, " ms)\n" );
        od;
    od;
    PrintTo( f, "# the products F_i x F_j of the 13 systems on 7^{1+2}_+ (validation/7_3):\n# [ i, j, signature ]; the number of products which failed the tests is in the component bad\n",
             "FS76_PRODUCT_SIGNATURES := rec( ids := ", ids, ", bad := ", bad, ", sigs := ", sigs, ",\n descs := ", descs, " );\n" );
    Read( f );
    return ValueGlobal( "FS76_PRODUCT_SIGNATURES" );
end;

# The signatures of the products from those of the factors: for an
# essential subgroup E of F_1 the subgroup E x S_2 is essential in F_1 x F_2
# with Out(E x S_2) = Out_{F_1}(E) x Out_{F_2}(S_2), and Out(S_1 x S_2) =
# Out_{F_1}(S_1) x Out_{F_2}(S_2).  No fusion system is constructed.
FS76_ProductSignaturesByFormula := function()
    local text, line, w, k, descs, sig, res, i, j, a, b;
    text := ReplacedString( StringFile( Concatenation( FS76_REPO, "/order76/validation/7_3/data/stage2.txt" ) ), "\\\n", "" );
    sig := fail;
    for line in SplitString( text, "\n" ) do
        if Length( line ) = 0 or line[1] = '#' then continue; fi;
        w := SplitString( line, ";" );
        if Int( w[1] ) <> 3 then continue; fi;
        k := Length( w[1] ) + Length( w[2] ) + Length( w[3] ) + 4;
        descs := SplitString( ReplacedString( line{[ k .. Length( line ) ]}, " | ", "\n" ), "\n" );
        sig := List( descs, FS76_SignatureOfLine );
    od;
    if sig = fail or Length( sig ) <> 13 then Error( "the 13 systems on 7^{1+2}_+" ); fi;
    res := [];
    for i in [ 1 .. 13 ] do
        for j in [ i .. 13 ] do
            a := sig[i]; b := sig[j];
            Add( res, [ i, j, [ a[1] * b[1], SortedList( Concatenation( List( a[2], y -> [ 7^5, y[4] * b[1] ] ), List( b[2], y -> [ 7^5, y[4] * a[1] ] ) ) ) ] ] );
        od;
    od;
    return res;
end;

# the list of SmallGroup(7^6,262) must contain the 91 products (with
# multiplicities, by signatures); the products which were constructed
# (FS76_ProductSignatures, possibly not all 91) must have the signatures
# given by the formula
FS76_ProductCheckByFormula := function()
    local res, mine, sigs, ok, s, m, f, r, x, y, n;
    res := FS76_ProductSignaturesByFormula();
    mine := FS76_PipelineSignatures( false ).( 262 );
    sigs := List( res, x -> x[3] );
    ok := true;
    for s in Set( sigs ) do
        m := [ Number( sigs, x -> x = s ), Number( mine, x -> x = s ) ];
        if m[1] > m[2] then Print( "signature ", s, ": ", m[1], " products, ", m[2], " systems of the list\n" ); ok := false; fi;
    od;
    Print( Length( sigs ), " products with ", Length( Set( sigs ) ), " signatures; ", Length( mine ), " systems in the list of SmallGroup(7^6,262), ",
           Number( mine, s -> s in sigs ), " of them with the signature of a product; all products accounted for: ", ok, "\n" );
    f := FS76_Path( "validation/7_6/product_signatures.g" );
    n := 0;
    if IsExistingFile( f ) then
        Read( f );
        r := ValueGlobal( "FS76_PRODUCT_SIGNATURES" );
        for x in r.sigs do
            y := First( res, z -> z[1] = x[1] and z[2] = x[2] );
            n := n + 1;
            if y[3] <> x[3] then Print( "the constructed product ", x[1], " x ", x[2], " has the signature ", x[3], ", the formula gives ", y[3], "\n" ); ok := false; fi;
        od;
        Print( n, " products were constructed and tested (saturated, O_7 = 1, O^7 = F; ", r.bad, " failures); their signatures agree with the formula: ", ok, "\n" );
        if r.bad > 0 then ok := false; fi;
    fi;
    return ok;
end;

FS76_ProductCheckFromFile := function()
    local r, mine, sigs, ok, s, m;
    r := FS76_ProductSignatures();
    Print( "7^{1+2}_+ x 7^{1+2}_+ has the library number ", r.ids, "\n" );
    mine := FS76_PipelineSignatures( false ).( r.ids[1] );
    sigs := List( r.sigs, x -> x[3] );
    ok := r.bad = 0 and Length( sigs ) = 91;
    for s in Set( sigs ) do
        m := [ Number( sigs, x -> x = s ), Number( mine, x -> x = s ) ];
        if m[1] > m[2] then Print( "signature ", s, ": ", m[1], " products, ", m[2], " systems of the list\n" ); ok := false; fi;
    od;
    Print( Length( sigs ), " products (", r.bad, " failures), ", Length( Set( sigs ) ), " signatures; ", Length( mine ), " systems in the list; all products accounted for: ", ok, "\n" );
    return ok;
end;

FS76_ProductCheck := function()
    local X, L, Fs, S, e, A, B, iso, FA, FB, i, j, F, d, sig, sigs, mine, ok, m, s, ids, bad, t;
    t := Runtime();
    Read( Concatenation( FS76_REPO, "/order76/validation/7_3/data/systems/3.g" ) );
    L := ValueGlobal( "FS76_SYSTEMS_3" );
    X := SmallGroup( 7^3, 3 );
    Fs := List( L, r -> FS76_SystemFromData( X, r.data ) );
    S := Image( IsomorphismPcGroup( DirectProduct( X, X ) ) );
    # the direct factors of S
    e := DirectFactorsOfGroup( S );
    if Length( e ) <> 2 or ForAny( e, U -> Size( U ) <> 7^3 ) then Error( "direct factors" ); fi;
    A := e[1]; B := e[2];
    iso := List( [ A, B ], U -> IsomorphismGroups( X, U ) );
    FA := List( Fs, F -> FS_TransportFusionSystem( F, iso[1] ) );
    FB := List( Fs, F -> FS_TransportFusionSystem( F, iso[2] ) );
    ids := FS76_LibraryNumbers( S );
    Print( "7^{1+2}_+ x 7^{1+2}_+ has the library number ", ids, "\n" );
    mine := FS76_PipelineSignatures( false ).( ids[1] );
    sigs := []; ok := true; bad := 0;
    for i in [ 1 .. Length( Fs ) ] do
        for j in [ i .. Length( Fs ) ] do
            F := FS76_ProductSystem( S, A, B, FA[i], FB[j] );
            if not ( IsSaturated( F ) and IsOpFTrivial( F ) and IsPPerfectFusionSystem( F ) ) then
                Print( "the product ", i, " x ", j, " is not saturated with O_7 = 1 and O^7 = F\n" ); ok := false; bad := bad + 1; continue;
            fi;
            d := FS76_Describe( F );
            sig := [ d.OutFS, SortedList( List( d.ess, x -> [ x.order, x.OutFE ] ) ) ];
            Add( sigs, sig );
            if not sig in mine then Print( "the product ", i, " x ", j, " with the signature ", sig, " is not in the list\n" ); ok := false; fi;
        od;
    od;
    for s in Set( sigs ) do
        m := [ Number( sigs, x -> x = s ), Number( mine, x -> x = s ) ];
        if m[1] > m[2] then Print( "signature ", s, ": ", m[1], " products, ", m[2], " systems of the list\n" ); ok := false; fi;
    od;
    Print( Length( sigs ), " products (", bad, " failures), ", Length( Set( sigs ) ), " signatures; ", Length( mine ), " systems in the list; all products accounted for: ", ok, " (", Runtime() - t, " ms)\n" );
    return ok;
end;
