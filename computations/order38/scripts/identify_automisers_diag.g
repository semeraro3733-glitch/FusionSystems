#############################################################################
##
##  identify_automisers_diag.g   The automisers of S_1 x A_4 in the diagonal
##                               systems (E_i x C_j)_triangle on
##                               1387745 = 3^{1+2}_+ x C, recorded in
##                               data/stage2.txt by their orders 1536, 3072
##                               (and for 1536 a StructureDescription).
##
##  In the diagonal subsystem (F_a x F_b)_triangle of F_a x F_b, built from
##  subsystems F_a' < F_a and F_b' < F_b of index 2, the automiser of
##  S_1 x E is the subgroup of index 2 of A x B = Out_{F_a}(S_1) x Out_{F_b}(E)
##  formed by the pairs (a,b) with a in A_0 = Out_{F_a'}(S_1) if and only if
##  b in B_0 = Out_{F_b'}(E) (Section "Products" of the paper).  Here
##    A = D_8 > A_0 = 2^2 (E_1 < E_3)  or  A = SD_16 > A_0 = D_8 (E_2 < E_4),
##    B = Out_{C_7}(A_4) = Out_{C_9}(A_4) = 2 wr S_4 = W(B_4) acting on
##        A_4 = 3^4 by signed permutation matrices, and
##    B_0 = W(D_4) = 2^3:S_4 (C_1 < C_7)  or  B_0 = 2 wr S_4 meet SL_4(3)
##        = Q_8:S_4 (C_4 < C_9).
##  The script builds the four groups, compares them, and compares the two of
##  order 1536 with the description recorded by Stage 2.
##  Output: ../data/automisers/identify_automisers_diag.txt
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
LoadPackage( "FusionSystems", false );

FS38_Fibre := function( A, A0, B, B0 )
    local D, e1, e2, a, b, P;
    D := DirectProduct( A, B );
    e1 := Embedding( D, 1 ); e2 := Embedding( D, 2 );
    a := First( Elements( A ), x -> not x in A0 );
    b := First( Elements( B ), x -> not x in B0 );
    P := Group( Concatenation( List( GeneratorsOfGroup( A0 ), x -> Image( e1, x ) ),
                               List( GeneratorsOfGroup( B0 ), x -> Image( e2, x ) ),
                               [ Image( e1, a ) * Image( e2, b ) ] ) );
    if Size( P ) * 2 <> Size( A ) * Size( B ) then Error( "order" ); fi;
    return P;
end;

FS38_RunDiag := function()
    local out, Say, F, perms, sign, Mon, WD, T, D8, K, SD, D8in, P, names, i, j, recorded;
    out := OutputTextFile( FS_Repo( "order38/data/automisers/identify_automisers_diag.txt" ), false );
    SetPrintFormattingStatus( out, false );
    Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    F := GF(3);
    perms := List( GeneratorsOfGroup( SymmetricGroup( 4 ) ), p -> PermutationMat( p, 4, F ) );
    sign := function( l ) local m; m := IdentityMat( 4, F ); m{l}{l} := -IdentityMat( Length( l ), F ); return m; end;
    Mon := Group( Concatenation( perms, [ sign( [ 1 ] ) ] ) );
    WD := Group( Concatenation( perms, [ sign( [ 1, 2 ] ) ] ) );
    T := Intersection( Mon, SL( 4, F ) );
    Say( "# 2 wr S_4: IdGroup ", IdGroup( Mon ), "; W(D_4): ", IdGroup( WD ), "; 2 wr S_4 meet SL_4(3): ", IdGroup( T ), "\n" );
    D8 := DihedralGroup( 8 );
    K := First( NormalSubgroups( D8 ), N -> Size( N ) = 4 and IsElementaryAbelian( N ) );
    SD := SmallGroup( 16, 8 );
    D8in := First( NormalSubgroups( SD ), N -> Size( N ) = 8 and IdGroup( N ) = [ 8, 3 ] );
    Say( "# SD_16 = SmallGroup(16,8): ", StructureDescription( SD ), ", its D_8: ", StructureDescription( D8in ), "\n" );
    P := [ FS38_Fibre( D8, K, Mon, WD ), FS38_Fibre( D8, K, Mon, T ), FS38_Fibre( SD, D8in, Mon, WD ), FS38_Fibre( SD, D8in, Mon, T ) ];
    names := [ "(E_3 x C_7): (D_8 x 2wrS_4) over (2^2, W(D_4))", "(E_3 x C_9): (D_8 x 2wrS_4) over (2^2, Q_8:S_4)",
               "(E_4 x C_7): (SD_16 x 2wrS_4) over (D_8, W(D_4))", "(E_4 x C_9): (SD_16 x 2wrS_4) over (D_8, Q_8:S_4)" ];
    recorded := "((((((C4 x C2) : C4) : C2) : C2) : C3) : C2) : C2";
    for i in [ 1 .. 4 ] do
        Say( names[i], ": order ", Size( P[i] ), ", centre ", StructureDescription( Center( P[i] ) ),
             ", directly indecomposable ", Length( DirectFactorsOfGroup( P[i] ) ) = 1,
             ", abelian invariants ", AbelianInvariants( P[i] ), "\n" );
        if Size( P[i] ) = 1536 then
            Say( "   StructureDescription: ", StructureDescription( P[i] ), " (recorded by Stage 2: ", recorded, ")\n" );
        fi;
    od;
    for i in [ 1, 3 ] do
        Say( "# ", names[i], " isomorphic to ", names[i+1], ": ", IsomorphismGroups( P[i], P[i+1] ) <> fail, "\n" );
    od;
    Say( "DONE\n" );
    CloseStream( out );
end;

FS38_RunDiag();
QUIT;
