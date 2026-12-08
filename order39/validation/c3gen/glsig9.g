# Module signatures of T = 3^2 <= GL_n(3) (n = 4, 5, 6) for the tier-1 test GLT of filt9.h, 8 December 2026.
#
# GLT: let E be elementary abelian of rank n, essential (in the saturated system SC_F(Z_i) of Gautam's theorem), with
# T = Aut_S(E) = 3^2.  Then Aut_F(E) <= GL_n(3) has the Sylow 3-subgroup T and a strongly 3-embedded subgroup, so T is
# GL_n(3)-conjugate to one of the admissible T0 of the look-up tables (../order38 data gl4_table.g, gl5_3x3_table.g,
# gl6_3x3_table.g; the same test as in Stage 1a, FS38_Cheap, "the table test", module method).  GLSig is a
# conjugation invariant of T (and does not depend on the choice of generators), so T admissible implies that GLSig(T)
# is the signature of an admissible T0.  The tables list classes up to conjugacy; the signatures of the duals
# (inverse transposes, the other convention for the action) are added as well, so the convention does not matter.
#
# GLSig( X, Y ): X = t1 - 1, Y = t2 - 1 for generators t1, t2 of T (row vectors, v -> v X).  With
#   C = C_V(T) = lker [X | Y], C2 = lker [X^2 | XY | Y^2], R1 = [V, T] = rows X + rows Y, R2 = [V, T, T],
# the global code is sum_k a_k 8^k for (dim C, dim C2, dim R1, dim R2, dim C cap R1, dim C cap R2, dim C2 cap R1,
# dim C2 cap R2), and for each of the four lines <g> of T (G = g - 1, K = lker G, K2 = lker G^2, I = rows G,
# I2 = rows G^2) the line code is sum_k b_k 8^k for (dim K, dim K2, dim K cap R1, dim K cap R2, dim I cap C,
# dim I cap C2, dim I2 cap C, dim K cap I, dim K2 cap R1, dim K cap C2).  GLSig = [ global, sorted line codes ].
# filt9.h computes the same codes (glsig()).
#   run (after scripts/stage1a.g, which reads the tables): Read( "validation/c3gen/glsig9.g" ); GLSigWrite( file );
GLSigDim := function( L ) if L = [] then return 0; fi; return RankMat( L ); end;
GLSigCap := function( A, B ) return GLSigDim( A ) + GLSigDim( B ) - GLSigDim( Concatenation( A, B ) ); end;
GLSigLker := function( A ) local k; k := NullspaceMat( A ); return k; end;
GLSigCode := function( l ) return Sum( [ 1 .. Length( l ) ], k -> l[k] * 8^( k - 1 ) ); end;
GLSig := function( X, Y )
    local n, F, I, C, C2, R1, R2, glob, lines, G, K, K2, Im, I2, t1, t2, g;
    n := Length( X ); F := GF( 3 ); I := IdentityMat( n, F );
    C := GLSigLker( List( [ 1 .. n ], i -> Concatenation( X[i], Y[i] ) ) );
    C2 := GLSigLker( List( [ 1 .. n ], i -> Concatenation( ( X^2 )[i], ( X * Y )[i], ( Y^2 )[i] ) ) );
    R1 := Concatenation( X, Y ); R2 := Concatenation( X^2, X * Y, Y^2 );
    glob := GLSigCode( [ GLSigDim( C ), GLSigDim( C2 ), GLSigDim( R1 ), GLSigDim( R2 ), GLSigCap( C, R1 ), GLSigCap( C, R2 ),
                         GLSigCap( C2, R1 ), GLSigCap( C2, R2 ) ] );
    t1 := I + X; t2 := I + Y;
    lines := [];
    for g in [ t1, t2, t1 * t2, t1 * t2^2 ] do
        G := g - I;
        K := GLSigLker( G ); K2 := GLSigLker( G^2 ); Im := List( G ); I2 := List( G^2 );
        Add( lines, GLSigCode( [ GLSigDim( K ), GLSigDim( K2 ), GLSigCap( K, R1 ), GLSigCap( K, R2 ), GLSigCap( Im, C ), GLSigCap( Im, C2 ),
                                GLSigCap( I2, C ), GLSigCap( K, Im ), GLSigCap( K2, R1 ), GLSigCap( K, C2 ) ] ) );
    od;
    Sort( lines );
    return Concatenation( [ glob ], lines );
end;
# the signature of a group T = 3^2 <= GL_n(3) given by generators (any generating set)
GLSigOfGens := function( gens )
    local T, pc, I;
    T := Group( gens ); pc := Pcgs( T );
    if Size( T ) <> 9 or not IsElementaryAbelian( T ) then Error( "GLSigOfGens: not 3^2" ); fi;
    I := One( gens[1] );
    return GLSig( pc[1] - I, pc[2] - I );
end;
# the admissible signatures for n = 4, 5, 6 from the tables loaded by FS38 (FS38_GLTables), with the duals
GLSigAdmissible := function( n )
    local sigs, r, g;
    sigs := [];
    if not IsBound( FS38_GLTables[n] ) then Error( "GLSigAdmissible: no table for n = ", n ); fi;
    for r in FS38_GLTables[n] do
        if r.Ttype <> "3^2" or not IsList( r.cands ) or Length( r.cands ) = 0 then continue; fi;
        g := r.Tmats;
        AddSet( sigs, GLSigOfGens( g ) );
        AddSet( sigs, GLSigOfGens( List( g, x -> TransposedMat( x^-1 ) ) ) );
    od;
    return sigs;
end;
GLSigWrite := function( file )
    local n, s, x, rows;
    PrintTo( file, "/* admissible module signatures of T = 3^2 <= GL_n(3), n = 4, 5, 6 (glsig9.g; tables of ../order38/data, with duals) */\n" );
    for n in [ 4 .. 6 ] do
        s := GLSigAdmissible( n );
        AppendTo( file, "#define GLSIG_N", n, " ", Length( s ), "\n" );
        AppendTo( file, "static const unsigned long long GLSIG", n, "[", Maximum( 1, Length( s ) ), "][5] = {" );
        rows := List( s, x -> Concatenation( "{", JoinStringsWithSeparator( List( x, y -> Concatenation( String( y ), "ULL" ) ), ", " ), "}" ) );
        if rows = [] then rows := [ "{0, 0, 0, 0, 0}" ]; fi;
        AppendTo( file, JoinStringsWithSeparator( rows, ",\n    " ), "};\n" );
    od;
end;
