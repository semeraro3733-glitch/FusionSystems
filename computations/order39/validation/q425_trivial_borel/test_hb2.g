# Control for hypbound2.g (13 December 2026): for the groups of order 3^n (n in NS), every Borel subgroup is run
# with the options OPTS (default pPerfect := false, OpTriv := false: all saturated F, p-perfect or not, any O_3(F))
# by the package function itself, and foc(F) <= H [S, S] is checked for every system F found (hyp(F) <= H by the
# lemma, foc(F) = hyp(F) [S, S]); a p-perfect F needs H = S.  For the Borel subgroups with Aut_F(S) = Inn(S)
# the bound is compared with that of hypbound.g (FS39_TrivialBorelBound).
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
LoadPackage( "FusionSystems" );
Read( FS_Repo( "order39/validation/q425_trivial_borel/hypbound.g" ) );
Read( FS_Repo( "order39/validation/q425_trivial_borel/hypbound2.g" ) );
SetInfoLevel( InfoFusionSystems, 0 );
if not IsBound( NS ) then NS := [ 4, 5 ]; fi;
if not IsBound( OPTS ) then OPTS := rec( pPerfect := false, OpTriv := false ); fi;
Print( "# options ", OPTS, ", orders 3^", NS, "\n" );
# Borel subgroups, with H < S, with systems, with systems and H < S, systems, p-perfect systems, bad systems,
# trivial Borel subgroups where the two bounds differ
tot := [ 0, 0, 0, 0, 0, 0, 0, 0 ];
t0 := Runtime();
for n in NS do
    for id in [ 1 .. NumberSmallGroups( 3^n ) ] do
        S := SmallGroup( 3^n, id );
        if IsAbelian( S ) then continue; fi;
        d := FS_AllFusionSystemsSetup( S, ShallowCopy( OPTS ) );
        if IsBound( d.systems ) then continue; fi;
        for b in d.borels do
            r := FS39_BorelHypBound( S, b, d.proto, d.classcands );
            res := FS39_HB2_OrigForBorel( S, b, d.proto, d.classcands, d.opts );
            HS := ClosureGroup( r.H, DerivedSubgroup( S ) );
            bad := Filtered( res, F -> not IsSubset( HS, FocalSubgroup( F ) ) );
            diff := 0;
            if Size( b.model ) = 1 then
                r1 := FS39_TrivialBorelBound( S, b, d.proto, d.classcands );
                if r1.H <> r.H then diff := 1; fi;
            fi;
            tot := tot + [ 1, Minimum( 1, Size( S ) - Size( r.H ) ), Minimum( 1, Length( res ) ),
                           Minimum( 1, Length( res ) ) * Minimum( 1, Size( S ) - Size( r.H ) ),
                           Length( res ), Number( res, IsPPerfectFusionSystem ), Length( bad ), diff ];
            if Length( bad ) > 0 or diff > 0 or ( Length( res ) > 0 and Size( r.H ) < Size( S ) ) then
                Print( "# 3^", n, "#", id, ", |Out_F(S)| = ", Size( b.model ), ": ", Length( res ), " systems, p-perfect ",
                       Number( res, IsPPerfectFusionSystem ), ", |H| = ", Size( r.H ), " of ", Size( S ), ", |[S,K]| = ", Size( r.SK ),
                       ", classes ", r.classes, ", |foc(F)| ", List( res, F -> Size( FocalSubgroup( F ) ) ), ", bad ", Length( bad ),
                       ", differs from hypbound.g ", diff, "\n" );
            fi;
        od;
    od;
    Print( "# done 3^", n, ": totals [Borel, H < S, with systems, with systems and H < S, systems, p-perfect, bad, differ] ",
           tot, " (", Runtime() - t0, " ms)\n" );
od;
QUIT;
