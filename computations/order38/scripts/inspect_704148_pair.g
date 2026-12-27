#############################################################################
##
##  inspect_704148_pair.g   The two systems F_3, F_4 on 704148 with the same
##                          Out_F(S) = SD_16 and Out_F(E) = SigmaL_2(9):
##                          what distinguishes them.
##
##  For every system on 704148: Aut_F(S) in the model of Aut(S) (conjugacy
##  of the pairs), the images of Aut_F(S) in the automorphism groups of
##  Z(S), S/Phi(S), S/N_S(E) and N_S(E)/E.
##  Output: ../data/automisers/inspect_704148_pair.txt
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );

# the permutation image of a list of automorphisms of S on the cosets of the
# normal subgroup Y inside the characteristic subgroup X
FS38_QuotientAction := function( auts, X, Y )
    local hom, Q, elts;
    hom := NaturalHomomorphismByNormalSubgroup( X, Y );
    Q := Image( hom );
    elts := Elements( Q );
    return Group( List( auts, a -> PermList( List( elts, q -> Position( elts, Image( hom, Image( a, PreImagesRepresentative( hom, q ) ) ) ) ) ) ), () );
end;

FS38_RunPair := function()
    local out, Say, S, r, hS, A, k, F, E, N, Z, Fr, data, i, j, G, AE;
    out := OutputTextFile( FS_Repo( "order38/data/automisers/inspect_704148_pair.txt" ), false );
    SetPrintFormattingStatus( out, false );
    Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    S := SmallGroup( 6561, 704148 );
    r := FS38_Stage2( S, "704148", FS_Repo( "order38/logs/inspect_704148_pair_stage2.log" ), rec() );
    hS := FS_AutHandle( S );
    Z := Center( S ); Fr := FrattiniSubgroup( S );
    A := [];
    for k in [ 1 .. Length( r.systems ) ] do
        F := r.systems[k];
        E := F!.ess[1]; N := Normalizer( S, E );
        A[k] := ClosureGroup( hS.inn, FS_AutSubgroup( hS, F!.autSgens ) );
        data := [ Size( A[k] ) / Size( hS.inn ),
                  StructureDescription( FS38_QuotientAction( F!.autSgens, Z, TrivialSubgroup( Z ) ) ),
                  StructureDescription( FS38_QuotientAction( F!.autSgens, S, Fr ) ),
                  StructureDescription( FS38_QuotientAction( F!.autSgens, S, N ) ),
                  StructureDescription( FS38_QuotientAction( F!.autSgens, N, E ) ) ];
        Say( "704148 F", k, ": |Out_F(S)| = ", data[1], "; image on Z(S): ", data[2], ", on S/Phi(S): ", data[3],
             ", on S/N_S(E): ", data[4], ", on N_S(E)/E: ", data[5], "\n" );
        AE := FS_AutSubgroup( FS_AutHandle( E ), Concatenation( FS_AutSGenerators( F, E ), FS_AutFGenerators( F, E ) ) );
        Say( "   |Aut_F(E)| = ", Size( AE ), ", E normal in S: ", IsNormal( S, E ), ", S-classes of E: ", Index( S, N ), "\n" );
    od;
    for i in [ 1 .. Length( A ) ] do
        for j in [ i + 1 .. Length( A ) ] do
            if Size( A[i] ) = Size( A[j] ) then
                Say( "# Aut_F(S) of F", i, " and F", j, " conjugate in Aut(S): ", IsConjugate( hS.model, A[i], A[j] ), "\n" );
            fi;
        od;
    od;
    Say( "DONE\n" );
    CloseStream( out );
end;

FS38_RunPair();
QUIT;
