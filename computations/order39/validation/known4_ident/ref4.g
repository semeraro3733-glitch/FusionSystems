#############################################################################
##
##  validation/known4_ident/ref4.g   (13 December 2026)
##
##  The 3-fusion systems of finite groups G whose Sylow 3-subgroup is isomorphic to known.4 = Syl_3(Alt(21)) =
##  (C3 wr C3)^2 x C3, matched with the 72 stored systems on known.4 (data/systems/known.4.g, numbered as there and
##  as in run1.out of ident4.g).  This is the analogue for 3^9 of order38/scripts/reference_a18_all.g and
##  reference_a18_fix.g (Syl_3(Alt(18)) = (C3 wr C3)^2 in the 3^8 report).
##
##  For each G, given as a permutation group:  F := GroupFusionSystem( G, 3 ); O_3(F) = 1 and O^3(F) = F are checked;
##  F is transported to the stored presentation S of known.4 along an explicit isomorphism, built from the direct
##  factors C3, C3 wr C3, C3 wr C3 of both groups (IsomorphismGroups on the factors of order 3 and 81; the
##  isomorphism test of ANUPQ on the whole group took more than 5 minutes and 1.5 GB); then F is compared with each
##  stored system by FS_IsomorphismFusionSystemsSameS (in both directions), after the cheap invariants that
##  IsomorphismFusionSystems tests first.  Each result is printed as soon as it is known.
##
##  The classical groups are those of cross characteristic with |L|_3 = 3^9 and Sylow 3-subgroup
##  C3 wr Syl_3(Sym(7)) = C3 wr (C3 x C3) on 3 + 3 + 1 points, which is (C3 wr C3)^2 x C3:
##    3 || q+1:  PSp14(2), POmega14-(2), POmega16-(2), PSL14(2), PSL15(2), PSU8(2) (sum-zero part of C3^8);
##    3 || q-1:  PSL8(4) (sum-zero part of C3^8).
##  They act on the points (isotropic or singular points for the forms) of their natural modules; PSL_n(q) acts on
##  points and hyperplanes when its graph automorphism is wanted.
##
##  usage:  gap -q -b -o 6g -l "<gap root>;<repository>/gap" [-c 'REF4 := [ "Alt(21)", ... ];'] ref4.g
##
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order39/validation/r4c4_products/ident_products.g" ) );
SetPrintFormattingStatus( "*stdout*", false );

R4_S := PcGroupCode( 259903703777976785330044350025367552, 3^9 );
Read( FS_Repo( "order39/data/systems/known.4.g" ) );
R4_stored := List( FS39_SYSTEMS, r -> FS39_SystemFromData( R4_S, r.data ) );
R4_keys := List( FS39_SYSTEMS, r -> FSP_LineKey( r.desc ) );
R4_dfS := ShallowCopy( DirectFactorsOfGroup( R4_S ) );
SortBy( R4_dfS, Size );
Print( "known.4: ", Length( R4_stored ), " stored systems; direct factors ", List( R4_dfS, IdGroup ), "\n" );

# an isomorphism from a group P isomorphic to known.4 onto R4_S, factor by factor
R4_Iso := function( P )
    local isoP, Q, dfQ, gens, imgs, i, f;
    isoP := IsomorphismPcGroup( P );
    Q := Image( isoP );
    dfQ := ShallowCopy( DirectFactorsOfGroup( Q ) );
    SortBy( dfQ, Size );
    if List( dfQ, IdGroup ) <> List( R4_dfS, IdGroup ) then return fail; fi;
    gens := []; imgs := [];
    for i in [ 1 .. Length( dfQ ) ] do
        f := IsomorphismGroups( dfQ[i], R4_dfS[i] );
        Append( gens, GeneratorsOfGroup( dfQ[i] ) );
        Append( imgs, List( GeneratorsOfGroup( dfQ[i] ), x -> ImagesRepresentative( f, x ) ) );
    od;
    f := GroupHomomorphismByImages( Q, R4_S, gens, imgs );
    if f = fail or not IsBijective( f ) then return fail; fi;
    return CompositionMapping( f, isoP );
end;

# the stored systems isomorphic to the system FT on R4_S
R4_Match := function( FT )
    local hits, k, a, o;
    hits := [];
    a := Size( FS_AutFSModel( FT ) );
    o := FS_EssentialClassOrders( FT );
    for k in [ 1 .. Length( R4_stored ) ] do
        if Size( FS_AutFSModel( R4_stored[k] ) ) <> a then continue; fi;
        if FS_EssentialClassOrders( R4_stored[k] ) <> o then continue; fi;
        if FS_IsomorphismFusionSystemsSameS( FT, R4_stored[k] ) <> fail or FS_IsomorphismFusionSystemsSameS( R4_stored[k], FT ) <> fail then
            Add( hits, k );
        fi;
    od;
    return hits;
end;

R4_PermOnLines := function( G, v )
    local pts;
    pts := Set( Orbit( G, NormedRowVector( v ), OnLines ) );
    return rec( pts := pts, PG := Image( ActionHomomorphism( G, pts, OnLines ) ) );
end;

R4_IsotropicVector := function( G, d, q, sesqui )
    local M, Qf, f, v;
    if sesqui then
        M := InvariantSesquilinearForm( G ).matrix;
        f := v -> v * M * List( v, x -> x^RootInt( q ) );
    else
        Qf := InvariantQuadraticForm( G ).matrix;
        f := v -> v * Qf * v;
    fi;
    for v in GF( q )^d do
        if not IsZero( v ) and IsZero( f( v ) ) then return v; fi;
    od;
    return fail;
end;

# the entrywise Frobenius x -> x^2 on the points pts (normed vectors over GF(4))
R4_Frob := function( pts )
    return PermList( List( pts, v -> Position( pts, NormedRowVector( List( v, x -> x^2 ) ) ) ) );
end;

# SL(n,q) on the points and the hyperplanes of its projective space, with the graph and the field automorphism
R4_PGammaL := function( n, q )
    local G, pts, m, perm, PG, frob, graph;
    G := SL( n, q );
    pts := Set( Orbit( G, NormedRowVector( IdentityMat( n, GF( q ) )[1] ), OnLines ) );
    m := Length( pts );
    perm := function( g )
        local l, gi, i;
        l := [];
        gi := TransposedMat( g^-1 );
        for i in [ 1 .. m ] do
            l[i] := Position( pts, NormedRowVector( pts[i] * g ) );
            l[ m + i ] := m + Position( pts, NormedRowVector( pts[i] * gi ) );
        od;
        return PermList( l );
    end;
    PG := Group( List( GeneratorsOfGroup( G ), perm ) );
    graph := PermList( Concatenation( [ m + 1 .. 2 * m ], [ 1 .. m ] ) );
    if q = 4 then
        frob := List( pts, v -> Position( pts, NormedRowVector( List( v, x -> x^2 ) ) ) );
        frob := PermList( Concatenation( frob, frob + m ) );
    else
        frob := ();
    fi;
    return rec( PG := PG, graph := graph, frob := frob );
end;

R4_GROUPS := [
    [ "Alt(21)", function() return AlternatingGroup( 21 ); end ],
    [ "Sym(21)", function() return SymmetricGroup( 21 ); end ],
    [ "Alt(22)", function() return AlternatingGroup( 22 ); end ],
    [ "Alt(23)", function() return AlternatingGroup( 23 ); end ],
    [ "Sym(23)", function() return SymmetricGroup( 23 ); end ],
    [ "PSU8(2)", function() local G; G := SU( 8, 2 ); return R4_PermOnLines( G, R4_IsotropicVector( G, 8, 4, true ) ).PG; end ],
    [ "PSU8(2).2 (field)", function() local G, r; G := SU( 8, 2 ); r := R4_PermOnLines( G, R4_IsotropicVector( G, 8, 4, true ) );
                                      return ClosureGroup( r.PG, R4_Frob( r.pts ) ); end ],
    [ "POmega14-(2)", function() local G; G := Omega( -1, 14, 2 ); return R4_PermOnLines( G, R4_IsotropicVector( G, 14, 2, false ) ).PG; end ],
    [ "O14-(2)", function() local G; G := GO( -1, 14, 2 ); return R4_PermOnLines( G, R4_IsotropicVector( G, 14, 2, false ) ).PG; end ],
    [ "PSp14(2)", function() return R4_PermOnLines( Sp( 14, 2 ), IdentityMat( 14, GF(2) )[1] ).PG; end ],
    [ "PSL14(2)", function() return R4_PermOnLines( SL( 14, 2 ), IdentityMat( 14, GF(2) )[1] ).PG; end ],
    [ "PSL14(2).2 (graph)", function() local d; d := R4_PGammaL( 14, 2 ); return ClosureGroup( d.PG, d.graph ); end ],
    [ "PSL8(4)", function() return R4_PermOnLines( SL( 8, 4 ), IdentityMat( 8, GF(4) )[1] ).PG; end ],
    [ "PSL8(4).2 (field)", function() local r; r := R4_PermOnLines( SL( 8, 4 ), IdentityMat( 8, GF(4) )[1] );
                                      return ClosureGroup( r.PG, R4_Frob( r.pts ) ); end ],
    [ "PSL8(4).2 (graph)", function() local d; d := R4_PGammaL( 8, 4 ); return ClosureGroup( d.PG, d.graph ); end ],
    [ "PSL8(4).2 (graph.field)", function() local d; d := R4_PGammaL( 8, 4 ); return ClosureGroup( d.PG, d.graph * d.frob ); end ],
    [ "PSL8(4).2^2", function() local d; d := R4_PGammaL( 8, 4 ); return ClosureGroup( d.PG, [ d.graph, d.frob ] ); end ],
    [ "PSL15(2)", function() return R4_PermOnLines( SL( 15, 2 ), IdentityMat( 15, GF(2) )[1] ).PG; end ],
    [ "PSL15(2).2 (graph)", function() local d; d := R4_PGammaL( 15, 2 ); return ClosureGroup( d.PG, d.graph ); end ],
    [ "POmega16-(2)", function() local G; G := Omega( -1, 16, 2 ); return R4_PermOnLines( G, R4_IsotropicVector( G, 16, 2, false ) ).PG; end ],
    [ "O16-(2)", function() local G; G := GO( -1, 16, 2 ); return R4_PermOnLines( G, R4_IsotropicVector( G, 16, 2, false ) ).PG; end ] ];

if not IsBound( REF4 ) then REF4 := List( R4_GROUPS, R -> R[1] ); fi;

for R4_R in Filtered( R4_GROUPS, R -> R[1] in REF4 ) do
    R4_t := Runtime();
    R4_G := R4_R[2]();
    R4_e := Length( Filtered( Factors( Size( R4_G ) ), x -> x = 3 ) );
    Print( R4_R[1], ": degree ", NrMovedPoints( R4_G ), ", |G|_3 = 3^", R4_e, " (", Runtime() - R4_t, " ms)\n" );
    if R4_e <> 9 then Print( "  not of 3-part 3^9, skipped\n" ); continue; fi;
    R4_t := Runtime();
    R4_F := GroupFusionSystem( R4_G, 3 );
    Print( "  fusion system computed (", Runtime() - R4_t, " ms); O_3(F) = 1: ", IsOpFTrivial( R4_F ), ", O^3(F) = F: ",
           IsPPerfectFusionSystem( R4_F ), "\n" );
    Print( "  ", FS38_DescLine( FS38_Describe( R4_F ) ), "\n" );
    R4_iso := R4_Iso( R4_F!.S );
    if R4_iso = fail then Print( "  Sylow 3-subgroup not isomorphic to known.4 by its direct factors\n" ); continue; fi;
    R4_t := Runtime();
    R4_FT := FS_TransportFusionSystem( R4_F, R4_iso );
    R4_hits := R4_Match( R4_FT );
    Print( "  = stored ", R4_hits, " (", Runtime() - R4_t, " ms)\n" );
od;
Print( "DONE\n" );
QUIT;
