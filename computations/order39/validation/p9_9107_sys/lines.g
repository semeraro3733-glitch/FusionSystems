# lines.g (14 Dec 2026, 13:43 UTC): are helper B's groups p9.119950 and p9.119975 (parent 2187#9107, 4 systems each, the
# shapes of systems 3, 5, 8 and 12 on S_2 = p9.119983) Sylow 3-subgroups of extensions (L x L) Y of L x L, L = PSU_3(8),
# by a line Y of O = <delta_1, phi_1, delta_2, phi_2> = 3^4 (one in each D-orbit; the set-up of
# validation/r5c3_psu8/overgroups_s2.g, copied, with its global A renamed AutLL)?  overgroups_s2.out: the lines
# [ 0, 0, 0, 1 ] and [ 0, 1, 0, 1 ] have the cheap invariants of S_2 but other Sylow subgroups.  For each line: the
# cheap invariants of Syl_3((L x L) Y), and, where they equal those of p9.119950 or p9.119975, a comparison of the ANUPQ
# standard presentations (SPHom of overgroups_s2.g).  Output validation/p9_9107_sys/lines.out.
#   run (in order39): gap -q -b -o 4g -l ";<repo>/gap" validation/p9_9107_sys/lines.g
SizeScreen( [ 4096, 24 ] );
LoadPackage( "anupq", false );
OUT := "validation/p9_9107_sys/lines.out"; PrintTo( OUT, "" );
Out := function( arg ) CallFuncList( AppendTo, Concatenation( [ OUT ], arg ) ); end;
SPHom := function( G )
    local isoFp, F, epi, SP, P, gens, imgs;
    isoFp := IsomorphismFpGroup( G ); F := Image( isoFp );
    epi := EpimorphismPqStandardPresentation( F : Prime := PrimePGroup( G ), ClassBound := PClassPGroup( G ) );
    SP := Range( epi );
    P := PcGroupFpGroup( SP );
    gens := GeneratorsOfGroup( G );
    imgs := List( gens, g -> MappedWord( UnderlyingElement( ImagesRepresentative( epi, ImagesRepresentative( isoFp, g ) ) ),
                                         FreeGeneratorsOfFpGroup( SP ), GeneratorsOfGroup( P ) ) );
    return rec( P := P, hom := GroupHomomorphismByImages( G, P, gens, imgs ),
                ext := [ Length( FreeGeneratorsOfFpGroup( SP ) ), List( RelatorsOfFpGroup( SP ), ExtRepOfObj ) ] );
end;
# L x L on two copies of the 513 isotropic points of GF(64)^3, and the outer automorphisms
U := GU( 3, 8 ); form := InvariantSesquilinearForm( U ).matrix; F64 := GF( 64 );
iso := Filtered( NormedRowVectors( F64^3 ), v -> IsZero( v * form * List( v, x -> x^8 ) ) );
iso := Set( List( iso, Immutable ) ); n := Length( iso );
permOf := function( fun, shift )
    return PermList( Concatenation( [ 1 .. shift ], List( iso, v -> shift + PositionSorted( iso, NormedRowVector( fun( v ) ) ) ),
                                    [ shift + n + 1 .. 2 * n ] ){[ 1 .. 2 * n ]} );
end;
mat := M -> ( v -> v * M );
pw := e -> ( v -> List( v, x -> x^e ) );
L1 := List( GeneratorsOfGroup( SU( 3, 8 ) ), M -> permOf( mat( M ), 0 ) );
L2 := List( GeneratorsOfGroup( SU( 3, 8 ) ), M -> permOf( mat( M ), n ) );
B := Group( Concatenation( L1, L2 ) );
Md := First( GeneratorsOfGroup( U ), M -> Order( DeterminantMat( M ) ) = 9 );
while Md = fail do Md := PseudoRandom( U ); if Order( DeterminantMat( Md ) ) <> 9 then Md := fail; fi; od;
delta := [ permOf( mat( Md ), 0 ), permOf( mat( Md ), n ) ];
phi := [ permOf( pw( 4 ), 0 ), permOf( pw( 4 ), n ) ];
psi := [ permOf( pw( 8 ), 0 ), permOf( pw( 8 ), n ) ];
t := PermList( Concatenation( [ n + 1 .. 2 * n ], [ 1 .. n ] ) );
AutLL := ClosureGroup( B, Concatenation( delta, phi, psi, [ t ] ) );
Out( "|Aut(L x L) : L x L| = ", Size( AutLL ) / Size( B ), " (expected 2 * 18^2 = 648)\n" );
# the lines of O = F_3^4 (coordinates a, b, c, d of delta_1^a phi_1^b delta_2^c phi_2^d) up to D
F3 := GF( 3 ); one := One( F3 );
Dmats := [ DiagonalMat( [ -1, 1, 1, 1 ] * one ), DiagonalMat( [ 1, 1, -1, 1 ] * one ),
           PermutationMat( (1,3)(2,4), 4, F3 ) ];
Dgens := [ psi[1], psi[2], t ];
Dgrp := Group( Dmats );
lines := Set( List( Filtered( F3^4, v -> not IsZero( v ) ), NormedRowVector ) );
orbs := Orbits( Dgrp, lines, function( v, g ) return NormedRowVector( v * g ); end );
Out( Length( lines ), " lines of O in ", Length( orbs ), " D-orbits\n" );
elt := v -> delta[1]^IntFFE( v[1] ) * phi[1]^IntFFE( v[2] ) * delta[2]^IntFFE( v[3] ) * phi[2]^IntFFE( v[4] );
hom := GroupHomomorphismByImages( Dgrp, Group( Dgens ), Dmats, Dgens );   # D_8 -> permutations (mod L x L)
# cheap invariants of a 3-group of order 3^9 before the ANUPQ test
Inv := P -> [ Size( P ), RankPGroup( P ), List( PCentralSeries( P, 3 ), Size ), List( LowerCentralSeries( P ), Size ),
              List( DerivedSeriesOfGroup( P ), Size ), Size( Centre( P ) ), AbelianInvariants( P ), Exponent( P ),
              AbelianInvariants( Centre( P ) ), Size( Agemo( P, 3 ) ) ];
# the codes from data/stage1a/p9/u184_codes.txt (lines ID;2187;9107;age;code)
CODELINES := Filtered( SplitString( StringFile( "data/stage1a/p9/u184_codes.txt" ), "\n" ), l -> l <> "" );
CODEOF := function( id )
    local l, w;
    l := First( CODELINES, l -> StartsWith( l, Concatenation( String( id ), ";" ) ) );
    w := SplitString( l, ";" );
    if w[2] <> "2187" or w[3] <> "9107" then Error( "code line" ); fi;
    return Int( w[5] );
end;
GRPS := []; INVS := []; SPS := [];
for id in [ 119950, 119975, 119983 ] do
    G := PcGroupCode( CODEOF( id ), 3^9 );
    Add( GRPS, [ id, G ] ); Add( INVS, Inv( G ) ); Add( SPS, SPHom( G ).ext );
    Out( "p9.", id, ": invariants ", Inv( G ), "; direct factors ", List( DirectFactorsOfGroup( G ), Size ), "\n" );
od;
for orb in orbs do
    v := orb[1];
    y := elt( v );
    HY := ClosureGroup( B, y );
    S := SylowSubgroup( HY, 3 );
    Spc := Image( IsomorphismPcGroup( S ) );
    inv := Inv( Spc );
    m := Filtered( [ 1 .. 3 ], i -> INVS[i] = inv );
    Out( "Y = ", List( v, IntFFE ), " (orbit length ", Length( orb ), "): invariants equal to those of ",
         List( m, i -> GRPS[i][1] ) );
    if m <> [] then
        sp := SPHom( Spc ).ext;
        Out( "; standard presentation equal to that of ", List( Filtered( m, i -> SPS[i] = sp ), i -> GRPS[i][1] ) );
    fi;
    Out( "\n" );
od;
Out( "DONE\n" );
QUIT;
