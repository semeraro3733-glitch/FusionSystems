#############################################################################
##
##  blackburn_maxclass.g
##
##  The groups of maximal class 2221..2227 of order 3^8 as Blackburn groups
##  B(3,8;alpha,beta,gamma,delta) (presentation as in Parker-Semeraro,
##  "Algorithms for fusion systems ...", Appendix A.1), and, for every
##  system on them, the essential subgroups among
##     V_i = <s s_1^i, s_7>,  E_i = <s s_1^i, s_6, s_7>   (i = 0, 1, 2)
##  and the F-conjugacy between them (for the tables of the addendum in the
##  notation of that paper).
##  Output: ../data/blackburn_maxclass.txt
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
LoadPackage( "autpgrp" );

FS38_Blackburn := function( r, a, b, c, d )
    local F, s, x, rels, i, G, hom, P, sw;
    F := FreeGroup( Concatenation( [ "s" ], List( [ 1 .. r - 1 ], i -> Concatenation( "s", String( i ) ) ) ) );
    s := F.1;
    # x[i] = s_i for i = 1 .. r+1, with s_r = s_{r+1} = 1
    x := Concatenation( List( [ 1 .. r - 1 ], i -> F.( i + 1 ) ), [ One( F ), One( F ) ] );
    rels := [];
    for i in [ 2 .. r ] do Add( rels, Comm( x[i-1], s ) / x[i] ); od;          # R1
    Add( rels, Comm( x[1], x[2] ) / ( x[r-2]^a * x[r-1]^b ) );                    # R2
    Add( rels, Comm( x[1], x[3] ) / x[r-1]^a );                                   # R3
    for i in [ 4 .. r - 1 ] do Add( rels, Comm( x[1], x[i] ) ); od;               # R4
    Add( rels, s^3 / x[r-1]^d );                                                  # R5
    Add( rels, x[1]^3 * x[2]^3 * x[3] / x[r-1]^c );                               # R6 (p = 3)
    for i in [ 2 .. r - 1 ] do Add( rels, x[i]^3 * x[i+1]^3 * x[i+2] ); od;       # R7 (p = 3)
    G := F / rels;
    hom := EpimorphismPGroup( G, 3, r );
    P := Image( hom );
    if Size( P ) <> 3^r then return fail; fi;
    sw := List( GeneratorsOfGroup( G ), g -> Image( hom, g ) );
    return rec( P := P, s := sw[1], si := sw{[ 2 .. r ]} );
end;


FS38_VPerm := function()
    local t, b, P, V, A, gens, perm, a, imgs, out;
    out := OutputTextFile( FS_Repo( "order38/data/blackburn_vperm.txt" ), false );
    SetPrintFormattingStatus( out, false );
    for t in [ [ 0, 0, 0, 0 ], [ 0, 1, 0, 0 ], [ 0, 1, 1, 0 ] ] do
        b := FS38_Blackburn( 8, t[1], t[2], t[3], t[4] );
        P := b.P;
        V := List( [ 0 .. 2 ], i -> Subgroup( P, [ b.s * b.si[1]^i, b.si[7] ] ) );
        A := AutomorphismGroup( P );
        perm := [];
        for a in GeneratorsOfGroup( A ) do
            imgs := List( V, v -> Image( a, v ) );
            Add( perm, List( imgs, w -> PositionProperty( V, v -> IsConjugate( P, v, w ) ) ) );
        od;
        AppendTo( out, t, ": |Aut| = ", Size( A ), "; images of [V0,V1,V2] (index of the S-class, fail = none) under generators: ", Set( perm ), "\n" );
    od;
    AppendTo( out, "DONE\n" );
    CloseStream( out );
end;
FS38_VPerm();
QUIT;
