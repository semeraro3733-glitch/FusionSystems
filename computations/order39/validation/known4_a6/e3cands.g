# The automizer candidates for an elementary abelian E of order 3^7 with T = Aut_S(E) of order 9 acting on
# V = E as P1 + P2 + F (validation/known4_a6/README.md; 9 December 2026).  P1 and P2 are the permutation
# modules of T on T/<s2> and T/<s1> (s1 cycles the coordinates 1, 2, 3 and fixes 4, 5, 6; s2 the other way
# round), F is trivial (coordinate 7).  This is the situation of the class of E = 3^7 in Syl_3(Alt(21)) =
# W x W x C3 (W = C3 wr C3), where Stage 2 reports "too large for the enumeration of automizer candidates".
#
# By the README, a subgroup A of GL(V) with T as a Sylow 3-subgroup and a strongly 3-embedded subgroup has
# K = O^{3'}(A) isomorphic to A6 (V a module with composition factors M + 3 trivial ones, M the module of
# dimension 4) or to 2^5:A6 (V = U + F with U the monomial module of dimension 6), and A lies in N_GL(V)(K)
# with |A : K| prime to 3.  This script
#   1. computes H^1(A6, M) and H^1(A6, M^*) by cocycles on a presentation;
#   2. builds the modules V_0(U, W) + F^(3 - u - w) for all subspaces U of H^1(M^*) and W of H^1(M) with
#      u + w <= 3 (the gamma part is solved for; it exists iff the cup product vanishes and is unique since
#      H^1(A6, F_3) = 0), and keeps those on which the Sylow 3-subgroup acts as T on V (up to an
#      automorphism of T);
#   3. removes the duplicates up to isomorphism and twisting by Aut(A6) (i.e. up to GL(V)-conjugacy of the
#      image of A6);
#   4. computes N = N_GL(V)(K) = <K, units of End_K(V), the realized outer automorphisms> and the classes of
#      subgroups A of N containing K with |A : K| prime to 3;
#   5. does the same for K = 2^5:A6 on U + F (N = 2^6:S6 x 2);
#   6. conjugates every candidate so that it contains the standard T = <s1, s2> as a Sylow 3-subgroup, checks
#      that it has a strongly 3-embedded subgroup, and writes the generators to e3std7_cands.txt.
#   gap -q -b -o 2g e3cands.g   (from the directory order39; output: validation/known4_a6/e3cands.run)
SetPrintFormattingStatus( "*stdout*", false );
SizeScreen( [ 250, 24 ] );
LoadPackage( "FusionSystems", false );
F := GF( 3 ); one := One( F ); zero := Zero( F );
G := Group( (1,2,3,4,5), (4,5,6) );
if Size( G ) <> 360 then Error( "not A6" ); fi;
gens := GeneratorsOfGroup( G ); ng := Length( gens );
fpiso := IsomorphismFpGroupByGenerators( G, gens );
rels := List( RelatorsOfFpGroup( Range( fpiso ) ), LetterRepAssocWord );
Print( "# A6 = <(1,2,3,4,5), (4,5,6)>, a presentation with ", Length( rels ), " relators of lengths ", List( rels, Length ), "\n" );

EvalWord := function( w, mats )
    local m, i;
    m := mats[1]^0;
    for i in w do
        if i > 0 then m := m * mats[i]; else m := m * mats[-i]^-1; fi;
    od;
    return m;
end;

# the solutions x of an affine system: the sub-blocks extract( EvalWord( r, build( x ) ) ) vanish for all
# relators r; they depend affinely on x (checked below for the solution found)
AffineSolve := function( nv, build, extract )
    local x0, c0, A, i, x, sol;
    x0 := ListWithIdenticalEntries( nv, zero );
    c0 := Concatenation( List( rels, r -> extract( EvalWord( r, build( x0 ) ) ) ) );
    if nv = 0 then
        if ForAll( c0, IsZero ) then return rec( particular := [], null := [] ); fi;
        return fail;
    fi;
    A := [];
    for i in [ 1 .. nv ] do
        x := ShallowCopy( x0 ); x[i] := one;
        Add( A, Concatenation( List( rels, r -> extract( EvalWord( r, build( x ) ) ) ) ) - c0 );
    od;
    sol := SolutionMat( A, -c0 );
    if sol = fail then return fail; fi;
    return rec( particular := sol, null := NullspaceMat( A ) );
end;

# the module M of dimension 4 (the heart of the permutation module on 6 points)
P6 := PermutationGModule( G, F );
Mmod := First( MTX.CompositionFactors( P6 ), c -> c.dimension = 4 );
Mm := List( Mmod.generators, m -> ImmutableMatrix( F, m ) );
I4 := IdentityMat( 4, F );
if not ForAll( rels, r -> IsOne( EvalWord( r, Mm ) ) ) then Error( "M is not a representation" ); fi;
Print( "# M: dimension 4, absolutely irreducible: ", MTX.IsAbsolutelyIrreducible( Mmod ), "\n" );

# row cocycles (H^1(G, M)): z(gh) = z(g) M(h) + z(h), via [[M(g), 0], [z(g), 1]]
buildRow := function( x )
    return List( [ 1 .. ng ], i -> ImmutableMatrix( F, Concatenation(
        List( [ 1 .. 4 ], s -> Concatenation( Mm[i][s], [ zero ] ) ), [ Concatenation( x{[ 4 * i - 3 .. 4 * i ]}, [ one ] ) ] ) ) );
end;
extractRow := m -> m[5]{[ 1 .. 4 ]};
# column cocycles (H^1(G, M^*)): z(gh) = z(g) + M(g) z(h), via [[1, 0], [z(g), M(g)]]
buildCol := function( x )
    return List( [ 1 .. ng ], i -> ImmutableMatrix( F, Concatenation( [ Concatenation( [ one ], [ zero, zero, zero, zero ] ) ],
        List( [ 1 .. 4 ], s -> Concatenation( [ x[4 * ( i - 1 ) + s] ], Mm[i][s] ) ) ) ) );
end;
extractCol := m -> List( [ 2 .. 5 ], s -> m[s][1] );

H1Basis := function( build, extract, cob )
    local sol, Z, B, fs;
    sol := AffineSolve( 4 * ng, build, extract );
    Z := sol.null;
    B := BaseMat( List( IdentityMat( 4, F ), cob ) );
    if not ForAll( B, b -> SolutionMat( Z, b ) <> fail ) then Error( "coboundaries are not cocycles" ); fi;
    fs := BaseSteinitzVectors( Z, B ).factorspace;
    return rec( Z := Z, B := B, H := fs );
end;
hRow := H1Basis( buildRow, extractRow, m -> Concatenation( List( Mm, Mi -> m * ( Mi - I4 ) ) ) );
hCol := H1Basis( buildCol, extractCol, v -> Concatenation( List( Mm, Mi -> ( Mi - I4 ) * v ) ) );
Print( "# H^1(A6, M): dim Z^1 = ", Length( hRow.Z ), ", dim B^1 = ", Length( hRow.B ), ", dim H^1 = ", Length( hRow.H ), "\n" );
Print( "# H^1(A6, M^*): dim Z^1 = ", Length( hCol.Z ), ", dim B^1 = ", Length( hCol.B ), ", dim H^1 = ", Length( hCol.H ), "\n" );

# subspaces of F^2 (as lists of basis coefficient vectors)
Sub2 := [ [], [ [ one, zero ] ], [ [ zero, one ] ], [ [ one, one ] ], [ [ one, -one ] ], [ [ one, zero ], [ zero, one ] ] ];
SubName := function( s )
    if Length( s ) = 0 then return "0"; elif Length( s ) = 2 then return "all"; fi;
    return Concatenation( "<", String( List( s[1], IntFFE ) ), ">" );
end;

# the module V_0(U, W) + F^(3 - u - w) for coefficient bases cu (of U in hCol.H) and cw (of W in hRow.H)
BuildModule := function( cu, cw )
    local b, c, n, eps, del, build, extract, sol, mats, pad;
    b := Length( cu ); c := Length( cw ); n := b + 4 + c;
    eps := List( cu, a -> a * hCol.H );   # vectors of length 4 ng
    del := List( cw, a -> a * hRow.H );
    build := function( x )
        local res, i, m, s, t;
        res := [];
        for i in [ 1 .. ng ] do
            m := NullMat( n, n, F );
            for s in [ 1 .. b ] do m[s][s] := one; od;
            for s in [ 1 .. 4 ] do
                for t in [ 1 .. b ] do m[b + s][t] := eps[t][4 * ( i - 1 ) + s]; od;
                for t in [ 1 .. 4 ] do m[b + s][b + t] := Mm[i][s][t]; od;
            od;
            for s in [ 1 .. c ] do
                for t in [ 1 .. b ] do m[b + 4 + s][t] := x[( i - 1 ) * b * c + ( s - 1 ) * b + t]; od;
                for t in [ 1 .. 4 ] do m[b + 4 + s][b + t] := del[s][4 * ( i - 1 ) + t]; od;
                m[b + 4 + s][b + 4 + s] := one;
            od;
            Add( res, m );
        od;
        return res;
    end;
    extract := m -> Concatenation( List( [ 1 .. c ], s -> m[b + 4 + s]{[ 1 .. b ]} ) );
    sol := AffineSolve( b * c * ng, build, extract );
    if sol = fail then return fail; fi;
    mats := build( sol.particular );
    if not ForAll( rels, r -> IsOne( EvalWord( r, mats ) ) ) then Error( "BuildModule: not a representation" ); fi;
    pad := 3 - b - c;
    if pad > 0 then
        mats := List( mats, m -> ImmutableMatrix( F, DirectSumMat( m, IdentityMat( pad, F ) ) ) );
    else
        mats := List( mats, m -> ImmutableMatrix( F, m ) );
    fi;
    return rec( mats := mats, nullgamma := Length( sol.null ) );
end;

# the standard T on V = P1 + P2 + F
s1 := ImmutableMatrix( F, PermutationMat( (1,2,3), 7, F ) );
s2 := ImmutableMatrix( F, PermutationMat( (4,5,6), 7, F ) );
Tstd := Group( s1, s2 );
TstdMod := GModuleByMats( [ s1, s2 ], F );
RankProfile := function( T )
    return Collected( List( Filtered( AsList( T ), t -> not IsOne( t ) ), t -> RankMat( t - One( t ) ) ) );
end;
Print( "# standard T: ranks ", RankProfile( Tstd ), "\n" );
# a matrix X with X^-1 T' X = Tstd (T' a subgroup of order 9 of GL(7, 3)), or fail
ConjToTstd := function( Tp )
    local el, y1, y2, X, m;
    el := Filtered( AsList( Tp ), t -> not IsOne( t ) );
    for y1 in el do
        for y2 in el do
            if Size( Group( y1, y2 ) ) <> 9 then continue; fi;
            m := GModuleByMats( [ y1, y2 ], F );
            X := MTX.IsomorphismModules( m, TstdMod );
            if X <> fail then
                if X^-1 * y1 * X = s1 and X^-1 * y2 * X = s2 then return X; fi;
                if X * y1 * X^-1 = s1 and X * y2 * X^-1 = s2 then return X^-1; fi;
                Error( "ConjToTstd: unexpected convention" );
            fi;
        od;
    od;
    return fail;
end;

T0 := Group( (1,2,3), (4,5,6) );
autG := AutomorphismGroup( G );
outreps := List( RightCosets( autG, InnerAutomorphismsAutomorphismGroup( autG ) ), Representative );
Print( "# |Aut(A6)| = ", Size( autG ), ", ", Length( outreps ), " outer classes\n" );

# step 2: the modules
mods := [];
for cu in Sub2 do
    for cw in Sub2 do
        if Length( cu ) + Length( cw ) > 3 then continue; fi;
        r := BuildModule( cu, cw );
        if r = fail then
            Print( "# U = ", SubName( cu ), ", W = ", SubName( cw ), ": no module (cup product)\n" );
            continue;
        fi;
        hom := GroupHomomorphismByImages( G, GL( 7, F ), gens, r.mats );
        if hom = fail then Error( "not a homomorphism" ); fi;
        TV := Image( hom, T0 );
        Xc := ConjToTstd( TV );
        Print( "# U = ", SubName( cu ), ", W = ", SubName( cw ), ": gamma unique: ", r.nullgamma = 0, ", ranks on T0 ", RankProfile( TV ),
               ", dim C_V(T0) = ", Length( NullspaceMat( TransposedMat( Concatenation( List( GeneratorsOfGroup( TV ), g -> TransposedMat( g - One( g ) ) ) ) ) ) ),
               ", T0 conjugate to T: ", Xc <> fail, "\n" );
        if Xc <> fail then
            Add( mods, rec( U := SubName( cu ), W := SubName( cw ), mats := r.mats, hom := hom, X := Xc ) );
        fi;
    od;
od;

# step 3: duplicates up to isomorphism and twisting
Twist := function( md, alpha )
    return List( gens, g -> Image( md.hom, Image( alpha, g ) ) );
end;
reps := [];
for md in mods do
    dup := false;
    for rp in reps do
        for alpha in outreps do
            if MTX.IsomorphismModules( GModuleByMats( md.mats, F ), GModuleByMats( Twist( rp, alpha ), F ) ) <> fail then
                dup := true; Print( "# module (", md.U, ", ", md.W, ") is a twist of (", rp.U, ", ", rp.W, ")\n" ); break;
            fi;
        od;
        if dup then break; fi;
    od;
    if not dup then Add( reps, md ); fi;
od;
Print( "# ", Length( reps ), " modules up to isomorphism and Aut(A6): ", List( reps, md -> [ md.U, md.W ] ), "\n" );

# step 4: normalizers and the 3'-overgroups
cands := [];
for md in reps do
    Vmod := GModuleByMats( md.mats, F );
    KV := Group( md.mats );
    eb := MTX.BasisModuleEndomorphisms( Vmod );
    units := Filtered( List( Tuples( AsList( F ), Length( eb ) ), c -> c * eb ), m -> not IsZero( DeterminantMat( m ) ) );
    C := Group( IdentityMat( 7, F ) );
    for u in units do
        if not u in C then C := ClosureGroup( C, u ); fi;
    od;
    if Size( C ) <> Length( units ) then Error( "units" ); fi;
    outX := [];
    for alpha in outreps do
        Y := MTX.IsomorphismModules( Vmod, GModuleByMats( Twist( md, alpha ), F ) );
        if Y <> fail then Add( outX, Y ); fi;
    od;
    N := Group( Concatenation( md.mats, GeneratorsOfGroup( C ), outX ) );
    if not ForAll( GeneratorsOfGroup( N ), n -> ForAll( md.mats, m -> m^n in KV ) ) then Error( "N does not normalize K" ); fi;
    Print( "# module (", md.U, ", ", md.W, "): dim End_K(V) = ", Length( eb ), ", |C_GL(V)(K)| = ", Size( C ), " (",
           Collected( Factors( Size( C ) ) ), "), ", Length( outX ), " of the 4 outer classes realized, |N| = ", Size( N ),
           ", |N/K| = ", Size( N ) / 360, "\n" );
    if Size( N ) <> 360 * Size( C ) * Length( outX ) then Error( "|N|" ); fi;
    nat := NaturalHomomorphismByNormalSubgroup( N, KV );
    Q := Image( nat );
    for cl in ConjugacyClassesSubgroups( Q ) do
        H := Representative( cl );
        if Size( H ) mod 3 = 0 then continue; fi;
        A := PreImage( nat, H );
        Add( cands, rec( type := Concatenation( "A6, module (", md.U, ", ", md.W, ")" ), A := A, X := md.X, KO := Size( H ) ) );
    od;
od;

# step 5: K = 2^5:A6 on the monomial module U + F
pm := List( gens, g -> PermutationMat( g, 7, F ) );
dg := function( l ) local m, i; m := IdentityMat( 7, F ); for i in l do m[i][i] := -one; od; return ImmutableMatrix( F, m ); end;
Kmon := Group( Concatenation( pm, [ dg( [ 1, 2 ] ) ] ) );
Print( "# 2^5:A6: |K| = ", Size( Kmon ), "\n" );
if Size( Kmon ) <> 32 * 360 then Error( "2^5:A6" ); fi;
Nmon := Group( Concatenation( GeneratorsOfGroup( Kmon ), [ dg( [ 1 ] ), PermutationMat( (1,2), 7, F ), dg( [ 7 ] ) ] ) );
if not ForAll( GeneratorsOfGroup( Nmon ), n -> ForAll( GeneratorsOfGroup( Kmon ), m -> m^n in Kmon ) ) then Error( "Nmon" ); fi;
Print( "# |N| = ", Size( Nmon ), ", |N/K| = ", Size( Nmon ) / Size( Kmon ), "\n" );
nat := NaturalHomomorphismByNormalSubgroup( Nmon, Kmon );
Q := Image( nat );
Xmon := ConjToTstd( SylowSubgroup( Kmon, 3 ) );
for cl in ConjugacyClassesSubgroups( Q ) do
    H := Representative( cl );
    if Size( H ) mod 3 = 0 then continue; fi;
    Add( cands, rec( type := "2^5:A6, monomial", A := PreImage( nat, H ), X := Xmon, KO := Size( H ) ) );
od;

# step 6: conjugate to the standard T, checks, output
out := OutputTextFile( "validation/known4_a6/e3std7_cands.txt", false );
SetPrintFormattingStatus( out, false );
PrintTo( out, "# validation/known4_a6/e3cands.g: the automizer candidates (generators, rows of 7 entries 0/1/2) for E = 3^7 with T = <s1, s2>,\n" );
AppendTo( out, "# s1 = (1,2,3), s2 = (4,5,6) as permutation matrices; each line: <number>;<type>;<order>;<generators as a list of matrices>\n" );
n := 0;
for c in cands do
    n := n + 1;
    As := c.A^c.X;
    ok1 := IsSubset( As, Tstd ) and Size( As ) mod 27 <> 0;
    ok2 := HasStronglyPEmbeddedSubgroup( As, 3 );
    Print( "# candidate ", n, ": ", c.type, ", |A| = ", Size( As ), " = |K| * ", c.KO, ", contains T as a Sylow 3-subgroup: ", ok1,
           ", strongly 3-embedded subgroup: ", ok2, "\n" );
    if not ( ok1 and ok2 ) then Error( "candidate check" ); fi;
    AppendTo( out, n, ";", c.type, ";", Size( As ), ";", List( SmallGeneratingSet( As ), m -> List( m, row -> List( row, IntFFE ) ) ), "\n" );
od;
CloseStream( out );
Print( "# ", n, " candidates written to validation/known4_a6/e3std7_cands.txt\n" );
QUIT;
