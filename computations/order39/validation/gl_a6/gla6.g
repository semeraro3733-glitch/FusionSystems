# The subgroups Y = A6 of GL_n(3), n = 5, 6, whose module has composition factors 4, 1, ..., 1 (4 = the natural module
# of Omega_4^-(3) = A6), up to GL_n(3)-conjugacy, compared with the residua used for the look-up tables
# ../order38/data/gl5_3x3_table.g and gl6_3x3_table.g (built by ../order38/scripts/gl5direct.g and gl6direct.g, which
# assumed dim Ext^1_{A6}(1, 4) = 1; in fact H^1(A6, 4) has dimension 2).  For each class not among the old residua:
# the candidates H between Y and N_{GL_n(3)}(Y) with |H|_3 = 9 and a strongly 3-embedded subgroup (one per N(Y)-class),
# and the row of the old table whose T they belong to (or a new T-class).  14 December 2026.
#   run: gap -q -b -o 6g -l ";<repository>/gap" validation/gl_a6/gla6.g
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
if not IsBound( FS38_OpPrime ) then Read( FS_Repo( "order38/scripts/gltables.g" ) ); fi;
F3 := GF( 3 ); one := One( F3 );
A6 := AlternatingGroup( 6 );
pm := PermutationGModule( A6, F3 );
aug := First( MTX.BasesSubmodules( pm ), b -> Length( b ) = 5 );
N5 := MTX.InducedActionSubmodule( pm, aug );
H4 := MTX.InducedActionFactorModule( N5, First( MTX.BasesSubmodules( N5 ), b -> Length( b ) = 1 ) );
M4 := List( H4.generators, x -> ImmutableMatrix( F3, x ) );

# the affine group of <Ygens> <= GL_d(3) (matrices [[y,0],[v,1]], row convention) and its translation subgroup
Affine := function( Ygens, d )
    local blk, AG, Tr;
    blk := function( y, v )
        local m, i;
        m := NullMat( d + 1, d + 1, F3 );
        for i in [ 1 .. d ] do m[i]{[ 1 .. d ]} := y[i]; od;
        m[d+1]{[ 1 .. d ]} := v; m[d+1][d+1] := one;
        return ImmutableMatrix( F3, m );
    end;
    AG := Group( Concatenation( List( Ygens, y -> blk( y, ListWithIdenticalEntries( d, Zero( F3 ) ) ) ),
                                List( IdentityMat( d, F3 ), v -> blk( IdentityMat( d, F3 ), v ) ) ) );
    Tr := Subgroup( AG, List( IdentityMat( d, F3 ), v -> blk( IdentityMat( d, F3 ), v ) ) );
    return [ AG, Tr ];
end;
BlockDiag := function( a, b )
    local n, m, r, i;
    n := Length( a ); m := Length( b );
    r := NullMat( n + m, n + m, F3 );
    for i in [ 1 .. n ] do r[i]{[ 1 .. n ]} := a[i]; od;
    for i in [ 1 .. m ] do r[n+i]{[ n + 1 .. n + m ]} := b[i]; od;
    return ImmutableMatrix( F3, r );
end;
Dual := Y -> Group( List( GeneratorsOfGroup( Y ), y -> ImmutableMatrix( F3, TransposedMat( y^-1 ) ) ) );
# GL-conjugacy of two matrix groups isomorphic to A6: the modules agree up to an automorphism
A6Conj := function( Y1, Y2 )
    local iso, aut, reps, g1, M1, a;
    if Size( Y1 ) <> Size( Y2 ) or Length( One( Y1 ) ) <> Length( One( Y2 ) ) then return false; fi;
    iso := IsomorphismGroups( Y1, Y2 );
    if iso = fail then return false; fi;
    aut := AutomorphismGroup( Y1 );
    reps := RightTransversal( aut, InnerAutomorphismsAutomorphismGroup( aut ) );
    g1 := GeneratorsOfGroup( Y1 );
    M1 := GModuleByMats( g1, F3 );
    for a in reps do
        if MTX.IsomorphismModules( M1, GModuleByMats( List( g1, x -> ImageElm( iso, ImageElm( a, x ) ) ), F3 ) ) <> fail then return true; fi;
    od;
    return false;
end;
AddClass := function( list, Y )
    if Size( Y ) <> 360 then Error( "not of order 360" ); fi;
    if ForAny( list, X -> A6Conj( X, Y ) ) then return false; fi;
    Add( list, Y ); return true;
end;
Info1 := function( Y )
    local M, T;
    M := GModuleByMats( GeneratorsOfGroup( Y ), F3 );
    T := SylowSubgroup( Y, 3 );
    return [ List( MTX.Indecomposition( M ), x -> x[2].dimension ), Length( MTX.BasesMinimalSubmodules( M ) ),
             "socle dims", List( MTX.BasesMinimalSubmodules( M ), Length ),
             Collected( List( Filtered( AsList( T ), x -> not IsOne( x ) ), FS38_JordanSig ) ) ];
end;

# n = 5
cls5 := [];
AddClass( cls5, Group( List( M4, x -> BlockDiag( x, IdentityMat( 1, F3 ) ) ) ) );
af := Affine( M4, 4 );
for C in ComplementClassesRepresentatives( af[1], af[2] ) do AddClass( cls5, C ); AddClass( cls5, Dual( C ) ); od;
Print( "#5 ", Length( cls5 ), " classes of A6 in GL_5(3) with factors 4,1\n" );
for Y in cls5 do Print( "#5   ", Info1( Y ), "\n" ); od;
# n = 6: extensions of the trivial module by each 5-dimensional class, and their duals
cls6 := [];
for Y5 in cls5 do
    af := Affine( GeneratorsOfGroup( Y5 ), 5 );
    for C in ComplementClassesRepresentatives( af[1], af[2] ) do AddClass( cls6, C ); AddClass( cls6, Dual( C ) ); od;
od;
Print( "#6 ", Length( cls6 ), " classes of A6 in GL_6(3) with factors 4,1,1\n" );
for Y in cls6 do Print( "#6   ", Info1( Y ), "\n" ); od;

# the residua A6 of the old table candidates, and the new classes
Extra := function( n, cls )
    local old, r, H, Y, new, G, iso, Gp, res, Yp, N, ints, candsY, T, Tm, pos, gm, k, row, t;
    old := [];
    for r in FS38_GLTables[n] do
        if not IsList( r.cands ) or Size( Group( r.Tmats ) ) <> 9 then continue; fi;
        for H in r.cands do
            H := Group( H );
            if Size( H ) mod 360 <> 0 then continue; fi;
            Y := PerfectResiduum( H );
            if Size( Y ) = 360 then AddClass( old, Y ); fi;
        od;
    od;
    new := Filtered( cls, Y -> not ForAny( old, X -> A6Conj( X, Y ) ) );
    Print( "#X n = ", n, ": ", Length( old ), " old A6 residua, ", Length( cls ), " classes, ", Length( new ), " new\n" );
    G := GL( n, 3 ); iso := IsomorphismPermGroup( G ); Gp := Image( iso );
    res := [];
    for Y in new do
        t := Runtime();
        Yp := Image( iso, Y );
        N := Normalizer( Gp, Yp );
        ints := Concatenation( [ Yp, N ], IntermediateSubgroups( N, Yp ).subgroups );
        candsY := [];
        for H in ints do
            if FS_PPart( Size( H ), 3 ) <> 9 then continue; fi;
            if not HasStronglyPEmbeddedSubgroup( H, 3 ) then continue; fi;
            if ForAny( candsY, K -> Size( K ) = Size( H ) and RepresentativeAction( N, K, H ) <> fail ) then continue; fi;
            Add( candsY, H );
        od;
        T := SylowSubgroup( Y, 3 );
        Tm := MinimalGeneratingSet( T );
        pos := fail; gm := fail;
        for k in [ 1 .. Length( FS38_GLTables[n] ) ] do
            r := FS38_GLTables[n][k];
            if not IsList( r.cands ) or Size( Group( r.Tmats ) ) <> 9 then continue; fi;
            gm := FS38_ModuleConjugator( r.Tmats, Tm );
            if gm <> fail then pos := k; break; fi;
        od;
        row := rec( n := n, oldrow := pos, info := Info1( Y ), NY := Size( N ) / 360,
                    Tmats := Tm, cands := [] );
        if pos <> fail then row.Tmats := FS38_GLTables[n][pos].Tmats; fi;
        for H in candsY do
            H := List( GeneratorsOfGroup( H ), x -> PreImagesRepresentative( iso, x ) );
            if pos <> fail then H := List( H, x -> gm * x * gm^-1 ); fi;
            H := Group( H );
            if not IsSubset( H, Group( row.Tmats ) ) then Error( "T not in the candidate" ); fi;
            Add( row.cands, rec( size := Size( H ), desc := StructureDescription( H ), gens := List( GeneratorsOfGroup( H ), x -> List( x, v -> List( v, IntFFE ) ) ),
                                 composition := List( MTX.CompositionFactors( GModuleByMats( GeneratorsOfGroup( H ), F3 ) ), m -> m.dimension ) ) );
        od;
        Print( "#X   new class ", row.info, ": |N(Y)/Y| = ", row.NY, ", T in old row ", pos, ", ", Length( row.cands ), " candidates ",
               List( row.cands, c -> [ c.size, c.desc ] ), " (", Runtime() - t, " ms)\n" );
        Add( res, row );
    od;
    return res;
end;
extra5 := Extra( 5, cls5 );
extra6 := Extra( 6, cls6 );
PrintTo( FS_Repo( "order39/validation/gl_a6/gla6_extra.g" ),
         "# the extra A6 candidates of the GL_5(3) and GL_6(3) tables (validation/gl_a6/gla6.g); Tmats as integer matrices\n",
         "GLA6_EXTRA := rec( n5 := ", List( extra5, r -> rec( oldrow := r.oldrow, Tmats := List( r.Tmats, x -> List( x, v -> List( v, IntFFE ) ) ), cands := r.cands, info := r.info ) ),
         ", n6 := ", List( extra6, r -> rec( oldrow := r.oldrow, Tmats := List( r.Tmats, x -> List( x, v -> List( v, IntFFE ) ) ), cands := r.cands, info := r.info ) ), " );\n" );
Print( "#DONE\n" );
QUIT;
