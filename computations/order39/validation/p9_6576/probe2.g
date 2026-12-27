# Probe 2 of p9 parent 2187#6576 (13 December 2026): for the lines LNS of res9x_2187_6576.txt, the candidates of
# order 3^7 left after Stage 1a and the prefilters: invariants of E, T = N_S(E)/E, and the Jordan types
# (ranks of (t-1)^k, k = 1..3) of the elements of T on V = E/Z(E), on Z(E)/E' and on E' (class 2 groups).
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
PORD := 2187; PID := 6576;
Read( FS_Repo( "order39/scripts/stage2.g" ) );
Read( FS39_Path( "validation/c3gen/setup9.g" ) );
if not IsBound( LNS ) then LNS := [ 1 ]; fi;
PB_lines := SplitString( StringFile( FS39_Path( "validation/c3gen/res9x_2187_6576.txt" ) ), "\n" );
PB_Group := function( ln )
    local w, P;
    w := SplitString( PB_lines[ln], " " );
    P := List( [ 1 .. m ], i -> [ IntChar( w[2][2*i-1] ) - 48, IntChar( w[2][2*i] ) - 48 ] ) * one;
    return PcGroupCode( CodePcGroup( MakeS9( P ) ), 3^9 );
end;
# the matrix of g (normalizing E, A <= B normal in E with B/A elementary abelian) on B/A
PB_Mat := function( B, A, g )
    local hom, Q, pcgs;
    hom := NaturalHomomorphismByNormalSubgroup( B, A );
    Q := Image( hom ); pcgs := Pcgs( Q );
    return List( pcgs, v -> ExponentsOfPcElement( pcgs, ImagesRepresentative( hom, PreImagesRepresentative( hom, v )^g ) ) ) * One( GF( 3 ) );
end;
PB_Ranks := function( M )
    local N;
    if Length( M ) = 0 then return []; fi;
    N := M - One( M );
    return [ RankMat( N ), RankMat( N^2 ), RankMat( N^3 ) ];
end;
for PB_ln in LNS do
    S := PB_Group( PB_ln );
    cheap := FS38_Cheap( S );
    if cheap.status <> "survive" then Print( "# line ", PB_ln, ": Stage 1a ", cheap.status, "\n" ); continue; fi;
    PB_rej := false;
    for PB_f in [ FS39_Pattern32Filter, FS39_E34Filter, FS39_PClass2Filter ] do
        if PB_rej then break; fi;
        pf := PB_f( S, cheap );
        if pf <> fail then
            if pf.status = "reject" then PB_rej := true; else cheap := pf.cheap; fi;
        fi;
    od;
    if PB_rej then Print( "# line ", PB_ln, ": rejected by the prefilters\n" ); continue; fi;
    Print( "# line ", PB_ln, ": candidates left ", List( cheap.cands, c -> Size( c.E ) ), "\n" );
    for c in Filtered( cheap.cands, c -> Size( c.E ) = 2187 ) do
        E := c.E; N := Normalizer( S, E ); Z := Centre( E ); D := DerivedSubgroup( E );
        T := N / E;
        Print( "#   |E| = 2187: normal ", IsNormal( S, E ), ", exp ", Exponent( E ), ", class ", NilpotencyClassOfGroup( E ),
               ", |Z| = ", Size( Z ), ", |E'| = ", Size( D ), ", |Phi| = ", Size( FrattiniSubgroup( E ) ), ", C_S(E) <= E ", IsSubset( E, Centralizer( S, E ) ),
               ", N_S(E)/E = ", IdGroup( T ), ", Z(S) <= E' ", IsSubset( D, Centre( S ) ), ", |Z(S)| = ", Size( Centre( S ) ), "\n" );
        if NilpotencyClassOfGroup( E ) = 2 and Exponent( E ) = 3 then
            tr := Filtered( RightTransversal( N, E ), g -> not g in E );
            Print( "#     Jordan ranks on E/Z, Z/E', E' of the 8 elements of T: ",
                   List( tr, g -> [ PB_Ranks( PB_Mat( E, Z, g ) ), PB_Ranks( PB_Mat( Z, D, g ) ), PB_Ranks( PB_Mat( D, TrivialSubgroup( E ), g ) ) ] ), "\n" );
        fi;
    od;
od;
QUIT;
