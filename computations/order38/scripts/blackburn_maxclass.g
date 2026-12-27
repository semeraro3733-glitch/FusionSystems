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
Read( FS_Repo( "order38/scripts/reference_products.g" ) );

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

FS38_RunBlackburn := function()
    local out, Say, B, t, id, S, matches, k, iso, b, V, E, Vn, En, subs, names, r, j, F, ess, row, P, e, i, l;
    out := OutputTextFile( FS_Repo( "order38/data/blackburn_maxclass.txt" ), false );
    SetPrintFormattingStatus( out, false );
    Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    B := [];
    for t in Tuples( [ 0, 1, 2 ], 4 ) do
        b := FS38_Blackburn( 8, t[1], t[2], t[3], t[4] );
        if b <> fail then b.params := t; Add( B, b ); fi;
    od;
    Say( Length( B ), " consistent parameter sets of order 3^8\n" );
    for id in [ 2221 .. 2227 ] do
        S := SmallGroup( 6561, id );
        matches := Filtered( B, b -> Exponent( b.P ) = Exponent( S ) and Collected( List( ConjugacyClasses( b.P ), c -> [ Order( Representative( c ) ), Size( c ) ] ) ) = Collected( List( ConjugacyClasses( S ), c -> [ Order( Representative( c ) ), Size( c ) ] ) ) and IsomorphismGroups( b.P, S ) <> fail );
        Say( id, ": B(3,8;a,b,c,d) for (a,b,c,d) in ", List( matches, b -> b.params ), "\n" );
        if id in [ 2222, 2227 ] or matches = [] then continue; fi;
        # as in Parker-Semeraro: the parameters with delta = 0, the least such
        b := First( matches, b -> b.params[4] = 0 );
        iso := IsomorphismGroups( b.P, S );
        V := List( [ 0 .. 2 ], i -> Image( iso, Subgroup( b.P, [ b.s * b.si[1]^i, b.si[7] ] ) ) );
        E := List( [ 0 .. 2 ], i -> Image( iso, Subgroup( b.P, [ b.s * b.si[1]^i, b.si[6], b.si[7] ] ) ) );
        subs := Concatenation( V, E );
        names := [ "V0", "V1", "V2", "E0", "E1", "E2" ];
        Say( "   using ", b.params, "; |V_i| = ", List( V, Size ), ", E_i: ", List( E, x -> IdGroup( x ) ),
             ", V_i S-conjugate: ", List( Combinations( [ 1 .. 3 ], 2 ), c -> IsConjugate( S, V[c[1]], V[c[2]] ) ),
             ", E_i S-conjugate: ", List( Combinations( [ 1 .. 3 ], 2 ), c -> IsConjugate( S, E[c[1]], E[c[2]] ) ), "\n" );
        r := FS38_Stage2( S, String( id ), Concatenation( FS_Repo( "order38/logs/stage2_" ), String( id ), "_bb.log" ), rec() );
        for j in [ 1 .. Length( r.systems ) ] do
            F := r.systems[j];
            row := [];
            for k in [ 1 .. Length( subs ) ] do
                P := subs[k];
                e := PositionProperty( F!.ess, x -> Size( x ) = Size( P ) and IsFConjugate( F, P, x ) );
                if e = fail then Add( row, Concatenation( names[k], ":-" ) );
                else
                    l := Filtered( [ 1 .. k - 1 ], i -> Size( subs[i] ) = Size( P ) and IsFConjugate( F, subs[i], P ) );
                    if l = [] then Add( row, Concatenation( names[k], ":ess", String( e ) ) );
                    else Add( row, Concatenation( names[k], ":~", names[l[1]] ) ); fi;
                fi;
            od;
            Say( "  F", j, ": ", JoinStringsWithSeparator( row, " " ), "; ", FS38_DescLine( r.descriptions[j] ), "\n" );
        od;
    od;
    Say( "DONE\n" );
    CloseStream( out );
end;
FS38_RunBlackburn();
QUIT;
