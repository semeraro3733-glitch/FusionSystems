#############################################################################
##
##  check_systems.g   scripts/e34.g against the known saturated fusion
##                    systems of order 3^9 (data/systems/*.g): no essential
##                    subgroup of a known system may be excluded (FS39_E34Test,
##                    with the rule for Out_S(E) non-trivial on E/Z(E),
##                    FS39_EabTest and FS39_TableTest are applied to every
##                    essential).  For every
##                    essential E of the type of e34.g (3^{1+2}_+ x 3^4 with
##                    |N_S(E) : E| = 9), print whether Out_S(E) acts
##                    trivially on E/Z(E) and the row of the GL_4(3) table
##                    (scripts/e34.g, FS39_E34Rows) of its image on Z(E)/Phi(E).
##
##  usage (from order39): gap -q -b -o 4g -l ";<repo>/gap" validation/e34/check_systems.g > validation/e34/check_systems.txt
##
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
SizeScreen( [ 4096, 100 ] );
FS39_E34Detail := function( S, E )
    local N, ZE, D, gE, gN, triv, pcM, mats, T2, rows;
    if Size( E ) <> 3^7 then return fail; fi;
    N := Normalizer( S, E );
    if Size( N ) / Size( E ) <> 9 then return fail; fi;
    ZE := Centre( E ); D := DerivedSubgroup( E );
    if Size( ZE ) <> 3^5 or Size( D ) <> 3 or Exponent( E ) <> 3 then return fail; fi;
    gE := GeneratorsOfGroup( E ); gN := GeneratorsOfGroup( N );
    triv := ForAll( gE, x -> ForAll( gN, s -> Comm( x, s ) in ZE ) );
    pcM := InducedPcgs( Pcgs( S ), ZE ) mod InducedPcgs( Pcgs( S ), D );
    mats := List( gN, s -> ImmutableMatrix( GF( 3 ), List( pcM, e -> ExponentsOfPcElement( pcM, e^s ) ) * One( GF( 3 ) ) ) );
    T2 := Group( mats, IdentityMat( 4, GF( 3 ) ) );
    rows := fail;
    if Size( T2 ) = 9 and IsElementaryAbelian( T2 ) then rows := FS39_E34RowsOf( T2 ); fi;
    return rec( trivialOnEZ := triv, T2 := Size( T2 ), T2cyclic := IsCyclic( T2 ), rows := rows, excluded := FS39_E34Test( S, E ).excluded );
end;
total := 0; typ := 0; bad := 0; nab := 0; nel := 0;
for f in SortedList( Filtered( DirectoryContents( FS39_Path( "data/systems" ) ), f -> Length( f ) > 2 and f{[ Length( f ) - 1 .. Length( f ) ]} = ".g" ) ) do
    label := f{[ 1 .. Length( f ) - 2 ]};
    w := SplitString( label, "." );
    if w[1] = "known" then fam := "known"; rc := [ "known", 0 ];
    else
        rc := List( SplitString( w[1]{[ 2 .. Length( w[1] ) ]}, "c" ), Int );
    fi;
    Unbind( FS39_SYSTEMS );
    Read( FS39_Path( "data/systems/", f ) );
    # the essentials which e34.g might exclude, by the descriptions: order 3^7, |Z| = 3^5, class 2
    # (any exponent; this includes all E with |Phi(E)| = 3), N:E = 9
    ndesc := Sum( FS39_SYSTEMS, sys -> Number( SplitString( sys.desc, ";" ), x -> PositionSublist( x, "3^7 (|Z|=243, cl 2, " ) <> fail and PositionSublist( x, "N:E=9," ) <> fail ) );
    # abelian essentials of order 3^6 with N:E = 9 (described without a parenthesis), for FS39_EabTest
    ndesc6 := Sum( FS39_SYSTEMS, sys -> Number( SplitString( sys.desc, ";" ), x -> PositionSublist( x, "3^6 [" ) <> fail and PositionSublist( x, "N:E=9," ) <> fail ) );
    if not IsBound( FS39_ReadFamily( rc[1], rc[2] )[ Int( w[2] ) ] ) then
        Print( label, ": ", Length( FS39_SYSTEMS ), " systems; the group is not stored here (helper unit); essential classes of order 3^7 with |Z| = 3^5, class 2 and N:E = 9 by the descriptions: ", ndesc,
               "; abelian of order 3^6 with N:E = 9: ", ndesc6, "\n" );
        continue;
    fi;
    S := FS39_Group( rc[1], rc[2], Int( w[2] ) );
    pcgsS := Pcgs( S );
    details := [];
    for sys in FS39_SYSTEMS do
        for e in sys.data.ess do
            total := total + 1;
            Es := SubgroupNC( S, List( e.gens, v -> PcElementByExponentsNC( pcgsS, v ) ) );
            # the other two tests of e34.g on every essential
            if IsAbelian( Es ) and AbelianInvariants( Es ) = [ 3, 3, 3, 3, 9 ] then nab := nab + 1; fi;
            if FS39_EabTest( S, Es ).excluded then bad := bad + 1; Print( "ERROR: ", label, ": FS39_EabTest excludes an essential of order ", Size( Es ), "\n" ); fi;
            if IsElementaryAbelian( Es ) then nel := nel + 1; fi;
            if FS39_TableTest( S, Es ).excluded then bad := bad + 1; Print( "ERROR: ", label, ": FS39_TableTest excludes an essential of order ", Size( Es ), "\n" ); fi;
            d := FS39_E34Detail( S, Es );
            if d = fail then
                if FS39_E34Test( S, Es ).excluded then bad := bad + 1; Print( "ERROR: ", label, " excluded essential of order ", Size( Es ), "\n" ); fi;
                continue;
            fi;
            typ := typ + 1;
            if d.excluded then bad := bad + 1; fi;
            Add( details, d );
        od;
    od;
    Print( label, ": ", Length( FS39_SYSTEMS ), " systems, ", Sum( FS39_SYSTEMS, s -> Length( s.data.ess ) ), " essentials (with multiplicity); of the e34 type: ",
           Length( details ), " ", Collected( List( details, d -> [ d.trivialOnEZ, d.T2, d.rows, d.excluded ] ) ), " (by the descriptions: ", ndesc, " S-classes)\n" );
od;
Print( "# essentials: ", total, ", of the e34 type ([trivial on E/Z(E), |T2|, rows, excluded]): ", typ, ", abelian C9 x 3^4: ", nab, ", elementary abelian: ", nel,
       ", excluded by e34.g (FS39_E34Test, FS39_EabTest or FS39_TableTest): ", bad, "\n" );
QUIT;
