#############################################################################
##
##  reference_factors.g
##
##  The factors of the direct products SmallGroup(6561,798624) =
##  3^{1+2}_+ x SmallGroup(243,26) and SmallGroup(6561,1387745) =
##  3^{1+2}_+ x SmallGroup(243,51) = 3^{1+2}_+ x C3 x (C3 wr C3):
##    (1) the systems A1..A4 on 3^{1+2}_+ = SmallGroup(27,3) and the groups
##        PSL3(3), Aut(PSL3(3)), M12, Aut(M12), 2F4(2)', 2F4(2);
##    (2) the systems on SmallGroup(243,51) and the groups Alt(12),
##        Sym(12), Alt(14), PSU5(2), PSU5(2):2, PSp8(2), POmega8+(2),
##        SO8+(2), PSL5(4) and its extensions by the graph and the field
##        automorphism;
##    (4) for SmallGroup(243,51) also PSL8(2), PSL9(2), POmega10+(2) and
##        their extensions by the graph automorphism;
##    (3) for SmallGroup(243,26): the fusion systems of SU3(8):2 and
##        PGU3(8):2 (the 2 the field automorphism of order 2), maximal
##        subgroups of 2F4(8) containing a Sylow 3-subgroup, to decide which
##        of the extraspecial subgroups are essential in F_S(2F4(8)).
##  Output: logs/reference_factors.log
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order38/scripts/stage2.g" ) );

FS38_PermOnLines := function( G, v )
    local pts;
    pts := Set( Orbit( G, NormedRowVector( v ), OnLines ) );
    return Image( ActionHomomorphism( G, pts, OnLines ) );
end;

FS38_IsotropicVector := function( G, d, q, sesqui )
    local M, v, f, Qf;
    if sesqui then
        M := InvariantSesquilinearForm( G ).matrix;
        f := v -> v * M * List( v, x -> x^RootInt( q ) );
    elif IsBound( InvariantQuadraticForm( G ).matrix ) then
        Qf := InvariantQuadraticForm( G ).matrix;
        f := v -> v * Qf * v;
    else
        M := InvariantBilinearForm( G ).matrix;
        f := v -> v * M * v;
    fi;
    for v in GF( q )^d do
        if not IsZero( v ) and IsZero( f( v ) ) then return v; fi;
    od;
    return fail;
end;

# G (a matrix group over GF(q^e)) on the orbit of the line <v>, extended by
# the field automorphism x -> x^r (the orbit must be invariant under it)
FS38_PermOnLinesWithFrobenius := function( G, v, r )
    local pts, act, frob;
    pts := Set( Orbit( G, NormedRowVector( v ), OnLines ) );
    act := List( GeneratorsOfGroup( G ), g -> PermList( List( pts, p -> PositionSorted( pts, NormedRowVector( p * g ) ) ) ) );
    frob := PermList( List( pts, p -> PositionSorted( pts, NormedRowVector( List( p, x -> x^r ) ) ) ) );
    return [ Group( act ), Group( Concatenation( act, [ frob ] ) ) ];
end;

# G on the orbit of the vector v (not of the line), extended by x -> x^r
FS38_PermOnVectorsWithFrobenius := function( G, v, r )
    local pts, act, frob;
    pts := Set( Orbit( G, v, OnRight ) );
    act := List( GeneratorsOfGroup( G ), g -> PermList( List( pts, p -> PositionSorted( pts, p * g ) ) ) );
    frob := PermList( List( pts, p -> PositionSorted( pts, List( p, x -> x^r ) ) ) );
    return [ Group( act ), Group( Concatenation( act, [ frob ] ) ) ];
end;

# SL(n,q) on points and hyperplanes, with the graph automorphism (the
# polarity of the standard dot product) and the field automorphism x -> x^r
FS38_SLWithGraph := function( n, q, r )
    local G, pts, N, idx, act, tau, frob, gens;
    G := SL( n, q );
    pts := Set( Orbit( G, NormedRowVector( One( G )[1] ), OnLines ) );
    N := Length( pts );
    idx := p -> PositionSorted( pts, NormedRowVector( p ) );
    # point p = <v>: index idx(v); hyperplane v^perp: index N + idx(v); g acts
    # on hyperplanes by v -> v * (g^-1)^T
    act := List( GeneratorsOfGroup( G ), g -> PermList( Concatenation(
              List( pts, p -> idx( p * g ) ), List( pts, p -> N + idx( p * TransposedMat( g^-1 ) ) ) ) ) );
    tau := PermList( Concatenation( [ N + 1 .. 2 * N ], [ 1 .. N ] ) );
    frob := PermList( Concatenation( List( pts, p -> idx( List( p, x -> x^r ) ) ), List( pts, p -> N + idx( List( p, x -> x^r ) ) ) ) );
    gens := rec( L := Group( act ), Lgraph := Group( Concatenation( act, [ tau ] ) ),
                 Lfield := Group( Concatenation( act, [ frob ] ) ), Lboth := Group( Concatenation( act, [ tau, frob ] ) ) );
    return gens;
end;

# optional arguments: the parts to run (default [ 1, 2, 3 ]) and the first
# reference group of part (2); with arguments the log is appended to
FS38_ReferenceFactors := function( arg )
    local out, Say, Match, M, U, G, H, F, t, A, SU38, GU38, v, parts, from2, refs2;
    parts := [ 1, 2, 3 ]; from2 := 1;
    if Length( arg ) > 0 then parts := arg[1]; fi;
    if Length( arg ) > 1 then from2 := arg[2]; fi;
    out := OutputTextFile( FS_Repo( "order38/logs/reference_factors.log" ), Length( arg ) > 0 ); SetPrintFormattingStatus( out, false );
    Say := function( arg ) CallFuncList( AppendTo, Concatenation( [ out ], arg ) ); end;
    Match := function( id, M, refs )
        local names, R, G, F, hit, t, j;
        names := List( M, F -> [] );
        for R in refs do
            t := Runtime();
            G := R[2]();
            if Size( G ) mod id[1] <> 0 or Size( G ) mod ( 3 * id[1] ) = 0 then Say( "  ", R[1], ": |G|_3 <> ", id[1], ", skipped\n" ); continue; fi;
            F := GroupFusionSystem( G, 3 );
            if IdGroup( F!.S ) <> id then Say( "  ", R[1], ": Sylow 3-subgroup SmallGroup", IdGroup( F!.S ), ", skipped\n" ); continue; fi;
            if not IsOpFTrivial( F ) or not IsPPerfectFusionSystem( F ) then
                Say( "  F_S(", R[1], "): O_3(F) = 1: ", IsOpFTrivial( F ), ", O^3(F) = F: ", IsPPerfectFusionSystem( F ), "; ", FS38_DescLine( FS38_Describe( F ) ), "\n" );
                continue;
            fi;
            hit := Filtered( [ 1 .. Length( M ) ], j -> IsIsomorphicFusionSystems( M[j], F ) );
            Say( "  F_S(", R[1], ") = ", hit, " (", Runtime() - t, " ms)\n" );
            for j in hit do Add( names[j], R[1] ); od;
        od;
        for j in [ 1 .. Length( M ) ] do Say( "  ", j, " [", JoinStringsWithSeparator( names[j], "; " ), "]: ", FS38_DescLine( FS38_Describe( M[j] ) ), "\n" ); od;
    end;
    # (1) 3^{1+2}_+
    if 1 in parts then
    M := AllFusionSystems( SmallGroup( 27, 3 ) );
    Say( "(1) ", Length( M ), " systems on 3^{1+2}_+\n" );
    Match( [ 27, 3 ], M, [
        [ "PSL3(3)", function() return PSL( 3, 3 ); end ],
        [ "Aut(PSL3(3))", function() return Image( IsomorphismPermGroup( AutomorphismGroup( PSL( 3, 3 ) ) ) ); end ],
        [ "M12", function() return MathieuGroup( 12 ); end ],
        [ "Aut(M12)", function() return Image( IsomorphismPermGroup( AutomorphismGroup( MathieuGroup( 12 ) ) ) ); end ],
        [ "2F4(2)'", function() return PrimitiveGroup( 1755, 1 ); end ],
        [ "2F4(2)", function() return PrimitiveGroup( 1755, 2 ); end ] ] );
    fi;
    # (2) SmallGroup(243,51) = C3 x (C3 wr C3)
    if 2 in parts then
    t := Runtime();
    M := AllFusionSystems( SmallGroup( 243, 51 ) );
    Say( "(2) ", Length( M ), " systems on SmallGroup(243,51) (", Runtime() - t, " ms)\n" );
    refs2 := [
        [ "Alt(12)", function() return AlternatingGroup( 12 ); end ],
        [ "Sym(12)", function() return SymmetricGroup( 12 ); end ],
        [ "Alt(14)", function() return AlternatingGroup( 14 ); end ],
        [ "PSU5(2)", function() local G; G := SU( 5, 2 ); return FS38_PermOnLines( G, FS38_IsotropicVector( G, 5, 4, true ) ); end ],
        [ "PSU5(2):2", function() local G; G := SU( 5, 2 ); return FS38_PermOnLinesWithFrobenius( G, FS38_IsotropicVector( G, 5, 4, true ), 2 )[2]; end ],
        [ "PSp8(2)", function() local G; G := Sp( 8, 2 ); return FS38_PermOnLines( G, One( G )[1] ); end ],
        [ "POmega8+(2)", function() local G; G := GO( 1, 8, 2 ); return FS38_PermOnLines( DerivedSubgroup( G ), FS38_IsotropicVector( G, 8, 2, false ) ); end ],
        [ "SO8+(2)", function() local G; G := GO( 1, 8, 2 ); return FS38_PermOnLines( G, FS38_IsotropicVector( G, 8, 2, false ) ); end ],
        [ "PSL5(4)", function() return FS38_SLWithGraph( 5, 4, 2 ).L; end ],
        [ "PSL5(4):2 (graph)", function() return FS38_SLWithGraph( 5, 4, 2 ).Lgraph; end ],
        [ "PSL5(4):2 (field)", function() return FS38_SLWithGraph( 5, 4, 2 ).Lfield; end ],
        [ "PSL5(4):2^2", function() return FS38_SLWithGraph( 5, 4, 2 ).Lboth; end ] ];
    Match( [ 243, 51 ], M, refs2{ [ from2 .. Length( refs2 ) ] } );
    fi;
    # (3) SmallGroup(243,26): SU3(8):2 and PGU3(8):2
    if 3 in parts then
    M := AllFusionSystems( SmallGroup( 243, 26 ) );
    Say( "(3) ", Length( M ), " systems on SmallGroup(243,26)\n" );
    for t in [ 1 .. Length( M ) ] do Say( "  B", t, ": ", FS38_DescLine( FS38_Describe( M[t] ) ), "\n" ); od;
    SU38 := SU( 3, 8 );
    # a vector of norm 1 (non-isotropic): SU3(8) acts faithfully on its orbit
    U := InvariantSesquilinearForm( SU38 ).matrix;
    v := First( GF( 64 )^3, x -> x * U * List( x, y -> y^8 ) = One( GF( 64 ) ) );
    H := FS38_PermOnVectorsWithFrobenius( SU38, v, 8 );
    for G in [ [ "SU3(8)", H[1] ], [ "SU3(8):2", H[2] ] ] do
        F := GroupFusionSystem( G[2], 3 );
        Say( "  F_S(", G[1], ") (|G| = ", Size( G[2] ), "): S = SmallGroup", IdGroup( F!.S ), ", O_3(F) = 1: ", IsOpFTrivial( F ), "; ", FS38_DescLine( FS38_Describe( F ) ), "\n" );
    od;
    GU38 := GU( 3, 8 );
    H := FS38_PermOnLinesWithFrobenius( GU38, FS38_IsotropicVector( GU38, 3, 64, true ), 8 );
    for G in [ [ "PGU3(8)", H[1] ], [ "PGU3(8):2", H[2] ] ] do
        F := GroupFusionSystem( G[2], 3 );
        Say( "  F_S(", G[1], ") (|G| = ", Size( G[2] ), "): S = SmallGroup", IdGroup( F!.S ), ", O_3(F) = 1: ", IsOpFTrivial( F ), "; ", FS38_DescLine( FS38_Describe( F ) ), "\n" );
    od;
    fi;
    # (4) SmallGroup(243,51): the linear groups of dimension 8, 9 with
    # 3 || q+1 (Sylow 3-subgroup of GL2(q) wr Sym(4)) and POmega10+(q) with
    # 3 || q+1, at q = 2, and their extensions by the graph automorphism
    if 4 in parts then
    M := AllFusionSystems( SmallGroup( 243, 51 ) );
    Say( "(4) ", Length( M ), " systems on SmallGroup(243,51)\n" );
    Match( [ 243, 51 ], M, [
        [ "PSL8(2)", function() return FS38_SLWithGraph( 8, 2, 2 ).L; end ],
        [ "PSL8(2):2", function() return FS38_SLWithGraph( 8, 2, 2 ).Lgraph; end ],
        [ "PSL9(2)", function() return FS38_SLWithGraph( 9, 2, 2 ).L; end ],
        [ "PSL9(2):2", function() return FS38_SLWithGraph( 9, 2, 2 ).Lgraph; end ],
        [ "POmega10+(2)", function() local G; G := GO( 1, 10, 2 ); return FS38_PermOnLines( DerivedSubgroup( G ), FS38_IsotropicVector( G, 10, 2, false ) ); end ],
        [ "SO10+(2)", function() local G; G := GO( 1, 10, 2 ); return FS38_PermOnLines( G, FS38_IsotropicVector( G, 10, 2, false ) ); end ] ] );
    fi;
    Say( "DONE\n" );
    CloseStream( out );
end;
