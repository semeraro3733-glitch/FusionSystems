#############################################################################
##
##  check_addendum_v2_claims.g
##
##  Structural statements of addendum_v2 checked by computer:
##  (1) 704128, 704148, 704154: the normal subgroups T of order 3^6
##      isomorphic to a Sylow 3-subgroup of PSL_3(9) = SmallGroup(729,469)
##      with S/T elementary abelian of order 9, and whether S splits over T;
##      the existence of elementary abelian subgroups of order 3^6.
##  (2) 704148, 704154: for the essential subgroups E = 3^4 of the systems,
##      N_S(E) and whether it is isomorphic to SmallGroup(729,469).
##  (3) 1396034, 1396035, 1396036 are 3^4 x SmallGroup(81,7), (81,8), (81,9).
##  Output: ../data/check_addendum_v2_claims.txt
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );

FS38_CheckClaims := function()
    local out, Say, id, S, Ns, T, splits, ea6, r, F, E, N, D, ids, M;
    out := OutputTextFile( FS_Repo( "order38/data/check_addendum_v2_claims.txt" ), false );
    SetPrintFormattingStatus( out, false );
    Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    for id in [ 704128, 704148, 704154 ] do
        S := SmallGroup( 6561, id );
        Ns := Filtered( NormalSubgroups( S ), N -> Size( N ) = 729 and IdGroup( N ) = [ 729, 469 ]
                        and IsElementaryAbelian( S / N ) );
        Say( id, ": normal T = SmallGroup(729,469) with S/T = 3^2: ", Length( Ns ), "; complements: ",
             List( Ns, T -> Length( ComplementClassesRepresentatives( S, T ) ) ), "\n" );
        # an elementary abelian subgroup of order 3^6 lies in no proper subgroup of
        # rank < 6; search the maximal elementary abelian subgroups containing Z(S)
        ea6 := ForAny( List( ConjugacyClassesSubgroups( S ), Representative ),
                       H -> Size( H ) = 729 and IsElementaryAbelian( H ) );
        Say( id, ": elementary abelian subgroup of order 3^6: ", ea6, "\n" );
        if id <> 704128 then
            r := FS38_Stage2( S, String( id ), Concatenation( FS_Repo( "order38/logs/stage2_" ), String( id ), "_claims.log" ), rec() );
            for F in r.systems do
                E := F!.ess[1];
                N := Normalizer( S, E );
                Say( id, ": essential E of order ", Size( E ), ", elementary abelian ", IsElementaryAbelian( E ),
                     ", |N_S(E)| = ", Size( N ), ", N_S(E) = SmallGroup(729,469): ", IdGroup( N ) = [ 729, 469 ],
                     ", normal in S: ", IsNormal( S, N ), "\n" );
            od;
        fi;
    od;
    for id in [ 1396034, 1396035, 1396036 ] do
        S := SmallGroup( 6561, id );
        D := DirectFactorsOfGroup( S );
        ids := List( Filtered( D, x -> Size( x ) > 3 ), IdGroup );
        Say( id, ": direct factors of orders ", List( D, Size ), ", non-cyclic factors ", ids, ", |Aut(S)| = ",
             Size( AutomorphismGroup( S ) ), "\n" );
    od;
    Say( "DONE\n" );
    CloseStream( out );
end;
FS38_CheckClaims();
QUIT;
