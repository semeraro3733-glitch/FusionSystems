#############################################################################
##
##  strongly_closed_794.g
##
##  The proper non-trivial strongly closed subgroups of the 79 saturated
##  fusion systems on S = SmallGroup(7^6,794) = A:7 (A = 7^5 elementary
##  abelian, S of maximal class), from data/systems/794.g.  A normal
##  subgroup T of S is strongly closed iff it is invariant under Aut_F(S)
##  and T cap E is invariant under Aut_F(E) for every essential E
##  (Alperin--Goldschmidt).  Output: ../data/strongly_closed_794.txt
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order76/data/systems/794.g" ) );
SC794 := function()
    local S, pcgs, el, out, Say, N, A, i, d, ok, T, a, imgs, e, gens, E, TE, x, res, desc;
    S := SmallGroup( 7^6, 794 ); pcgs := Pcgs( S );
    el := v -> PcElementByExponentsNC( pcgs, v );
    out := OutputTextFile( FS_Repo( "order76/data/strongly_closed_794.txt" ), false );
    SetPrintFormattingStatus( out, false );
    Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    N := Filtered( NormalSubgroups( S ), T -> Size( T ) > 1 and Size( T ) < Size( S ) );
    A := Filtered( N, T -> Size( T ) = 7^5 and IsElementaryAbelian( T ) );
    Say( "S = SmallGroup(7^6,794): ", Length( N ), " proper non-trivial normal subgroups; ",
         Length( A ), " elementary abelian of order 7^5; |Z(S)| = ", Size( Centre( S ) ),
         "; nilpotency class ", NilpotencyClassOfGroup( S ), "\n" );
    for i in [ 1 .. Length( FS76_SYSTEMS_794 ) ] do
        d := FS76_SYSTEMS_794[i].data;
        res := [];
        for T in N do
            ok := true;
            for imgs in d.autS do
                a := GroupHomomorphismByImagesNC( S, S, AsList( pcgs ), List( imgs, el ) );
                if Image( a, T ) <> T then ok := false; break; fi;
            od;
            if ok then
                for e in d.ess do
                    gens := List( e.gens, el );
                    E := SubgroupNC( S, gens );
                    TE := Intersection( T, E );
                    for imgs in e.auts do
                        a := GroupHomomorphismByImagesNC( E, E, gens, List( imgs, el ) );
                        if not IsSubset( TE, Image( a, TE ) ) then ok := false; break; fi;
                    od;
                    if not ok then break; fi;
                od;
            fi;
            if ok then Add( res, [ Size( T ), T in A, IsAbelian( T ) ] ); fi;
        od;
        Say( "F", i, ": ", res, "\n" );
    od;
    Say( "DONE\n" );
    CloseStream( out );
end;
SC794();
QUIT;
