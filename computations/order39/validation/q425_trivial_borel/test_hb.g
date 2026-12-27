# Control for hypbound.g (13 December 2026): for the groups of order 3^n (n in NS) with a Borel subgroup with
# Aut_F(S) = Inn(S), run that Borel subgroup with pPerfect := false (all saturated F with O_3(F) = 1, p-perfect
# or not) and check foc(F) <= H [S, S] for every system F found (hyp(F) <= H by the lemma, and
# foc(F) = hyp(F) [S, S]); a p-perfect F there would need H = S.
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
LoadPackage( "FusionSystems" );
Read( FS_Repo( "order39/validation/q425_trivial_borel/hypbound.g" ) );
SetInfoLevel( InfoFusionSystems, 0 );
if not IsBound( NS ) then NS := [ 4, 5 ]; fi;
if not IsBound( OPTS ) then OPTS := rec( pPerfect := false ); fi;
Print( "# options ", OPTS, ", orders 3^", NS, "\n" );
tot := [ 0, 0, 0, 0, 0 ];   # groups with a trivial Borel subgroup, with systems there, systems, p-perfect systems, bad
for n in NS do
    for id in [ 1 .. NumberSmallGroups( 3^n ) ] do
        S := SmallGroup( 3^n, id );
        if IsAbelian( S ) then continue; fi;
        d := FS_AllFusionSystemsSetup( S, ShallowCopy( OPTS ) );
        if IsBound( d.systems ) then continue; fi;
        b := First( d.borels, b -> Size( b.model ) = 1 );
        if b = fail then continue; fi;
        r := FS39_TrivialBorelBound( S, b, d.proto, d.classcands );
        res := FS_FusionSystemsForBorel( S, b, d.proto, d.classcands, d.opts );
        HS := ClosureGroup( r.H, DerivedSubgroup( S ) );
        bad := Filtered( res, F -> not IsSubset( HS, FocalSubgroup( F ) ) );
        tot := tot + [ 1, Minimum( 1, Length( res ) ), Length( res ), Number( res, IsPPerfectFusionSystem ), Length( bad ) ];
        if Length( res ) > 0 or Length( bad ) > 0 then
            Print( "# 3^", n, "#", id, ": ", Length( res ), " systems in the trivial Borel subgroup, p-perfect ", Number( res, IsPPerfectFusionSystem ),
                   ", |H| = ", Size( r.H ), " of ", Size( S ), ", |foc(F)| ", List( res, F -> Size( FocalSubgroup( F ) ) ), ", bad ", Length( bad ), "\n" );
        fi;
    od;
    Print( "# done 3^", n, ": totals ", tot, "\n" );
od;
QUIT;
