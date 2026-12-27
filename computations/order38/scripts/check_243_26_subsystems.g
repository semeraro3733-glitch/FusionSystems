#############################################################################
##
##  check_243_26_subsystems.g
##
##  Which of the seven saturated fusion systems B1, ..., B7 on
##  S = SmallGroup(243,26) (O_3 = 1 = O^3) contain a copy (an Aut(S)-
##  conjugate) of F_S(SU3(8):2), of F_S(PGU3(8):2), or of both?  A system
##  F' is contained in B if Aut_F'(S) <= Aut_B(S) and Aut_F'(E) <= Aut_B(E)
##  for the essential subgroups E of F'.  Since B is invariant under
##  Aut_B(S), the Aut(S)-conjugates of F' are run through modulo Aut_B(S).
##  (A group containing SU3(8):2 and PGU3(8):2 with a common Sylow
##  3-subgroup would give a saturated system containing copies of both.)
##  Output: logs/check_243_26_subsystems.log
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/reference_factors.g" ) );

# the system F transported along the isomorphism phi: S0 -> F!.S
FS38_TransportFS := function( F, S0, phi )
    local inv, ess, auts, k, E, E0, conj;
    inv := InverseGeneralMapping( phi );
    conj := function( a, E, E0 )   # a in Aut(E), E = phi(E0): the automorphism of E0
        local g;
        g := GeneratorsOfGroup( E0 );
        return GroupHomomorphismByImagesNC( E0, E0, g, List( g, x -> ImagesRepresentative( inv, ImagesRepresentative( a, ImagesRepresentative( phi, x ) ) ) ) );
    end;
    ess := []; auts := [];
    for k in [ 1 .. Length( F!.ess ) ] do
        E := F!.ess[k]; E0 := PreImage( phi, E );
        Add( ess, E0 ); Add( auts, List( F!.essauts[k], a -> conj( a, E, E0 ) ) );
    od;
    return FusionSystem( S0, List( F!.autSgens, a -> conj( a, F!.S, S0 ) ), ess, auts );
end;

# the image of F under alpha in Aut(S0)
FS38_ConjugateFS := function( F, alpha )
    local S0, ess, auts, k, E, E1, conj;
    S0 := F!.S;
    conj := function( a, E, E1 )   # a in Aut(E), E1 = alpha(E): alpha^-1 a alpha on E1
        local g;
        g := GeneratorsOfGroup( E1 );
        return GroupHomomorphismByImagesNC( E1, E1, g, List( g, x -> ImagesRepresentative( alpha, ImagesRepresentative( a, PreImagesRepresentative( alpha, x ) ) ) ) );
    end;
    ess := []; auts := [];
    for k in [ 1 .. Length( F!.ess ) ] do
        E := F!.ess[k]; E1 := Image( alpha, E );
        Add( ess, E1 ); Add( auts, List( F!.essauts[k], a -> conj( a, E, E1 ) ) );
    od;
    return FusionSystem( S0, List( F!.autSgens, a -> conj( a, S0, S0 ) ), ess, auts );
end;

FS38_ContainedIn := function( Fp, B )
    local A, k, E;
    A := AutF( B, B!.S );
    if not ForAll( Fp!.autSgens, a -> a in A ) then return false; fi;
    for k in [ 1 .. Length( Fp!.ess ) ] do
        E := Fp!.ess[k];
        A := AutF( B, E );
        if not ForAll( Fp!.essauts[k], a -> a in A ) then return false; fi;
    od;
    return true;
end;

FS38_Check243_26 := function()
    local out, Say, S0, M, AutS0, SU38, U, v, H1, GU38, H2, Fs, names, j, F, phi, Fp, i, B, AB, T, alpha, hits, both, h1, h2;
    out := OutputTextFile( FS_Repo( "order38/logs/check_243_26_subsystems.log" ), false ); SetPrintFormattingStatus( out, false );
    Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    S0 := SmallGroup( 243, 26 );
    M := AllFusionSystems( S0 );
    AutS0 := AutomorphismGroup( S0 );
    Say( Length( M ), " systems on SmallGroup(243,26), |Aut(S)| = ", Size( AutS0 ), "\n" );
    SU38 := SU( 3, 8 );
    U := InvariantSesquilinearForm( SU38 ).matrix;
    v := First( GF( 64 )^3, x -> x * U * List( x, y -> y^8 ) = One( GF( 64 ) ) );
    H1 := FS38_PermOnVectorsWithFrobenius( SU38, v, 8 )[2];
    GU38 := GU( 3, 8 );
    H2 := FS38_PermOnLinesWithFrobenius( GU38, FS38_IsotropicVector( GU38, 3, 64, true ), 8 )[2];
    names := [ "SU3(8):2", "PGU3(8):2" ];
    Fs := [];
    for j in [ 1, 2 ] do
        F := GroupFusionSystem( [ H1, H2 ][j], 3 );
        phi := IsomorphismGroups( S0, F!.S );
        Fp := FS38_TransportFS( F, S0, phi );
        Add( Fs, Fp );
        Say( "F_S(", names[j], ") on S: ", FS38_DescLine( FS38_Describe( Fp ) ), "\n" );
    od;
    for i in [ 1 .. Length( M ) ] do
        B := M[i];
        AB := Subgroup( AutS0, List( Concatenation( FS_InnerAutGenerators( S0 ), B!.autSgens ),
                  a -> GroupHomomorphismByImagesNC( S0, S0, GeneratorsOfGroup( S0 ), List( GeneratorsOfGroup( S0 ), x -> ImagesRepresentative( a, x ) ) ) ) );
        # F'^alpha (x -> alpha(a(alpha^-1(x)))) depends only on the coset
        # alpha * AB (GAP's product: first alpha, then an element of AB)
        T := List( RightTransversal( AutS0, AB ), t -> t^-1 );
        hits := [];
        for j in [ 1, 2 ] do
            Add( hits, Filtered( [ 1 .. Length( T ) ], t -> FS38_ContainedIn( FS38_ConjugateFS( Fs[j], T[t] ), B ) ) );
        od;
        Say( "B", i, " (|Aut_B(S)| = ", Size( AB ), ", ", Length( T ), " cosets): contains a copy of F_S(SU3(8):2): ", hits[1] <> [],
             " (", Length( hits[1] ), " cosets), of F_S(PGU3(8):2): ", hits[2] <> [], " (", Length( hits[2] ), " cosets)\n" );
    od;
    Say( "DONE\n" );
    CloseStream( out );
end;
