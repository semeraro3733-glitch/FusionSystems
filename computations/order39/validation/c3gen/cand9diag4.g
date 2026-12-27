# Diagnostics for the tier-1 residue, part 4 (8 December 2026): for the residual normal candidates with T = C_3, the
# chain of characteristic subgroups that r3zlib's kst test uses (NamedChars, CharLattice, BestChains), with the
# orders of its members, their names, and the action of tau on the factors; and where c ([W, tau] = <c>,
# W = Omega_1(Z(E))) lies.
#   run: gap scripts/unit1a.g -c 'PORD := 2187; PID := 6577; SMP := "cand9kst_2187_6577.smp";' validation/c3gen/cand9diag4.g
NSAMPLE := 0; WRITEDATA := false; NOQUIT := true; if IsBound( DTAG ) then TAG := DTAG; else TAG := "diag4"; fi;
Read( FS39_Path( "validation/c3gen/cand9.g" ) );
L3 := x -> LogInt( Size( x ), 3 );
f := InputTextFile( FS39_Path( Concatenation( "validation/c3gen/", SMP ) ) );
txt := ReadAll( f ); CloseStream( f );
txt := ReplacedString( txt, "\\\n", "" );
toks := SplitString( txt, " \n", " \n" );
pos := 1;
while pos <= Length( toks ) do
    if toks[pos] <> "S" then pos := pos + 1; continue; fi;
    k := Int( toks[pos+1] ); pd := toks[pos+3]; nt := Int( toks[pos+4] );
    pos := pos + 5 + nt;
    P := List( [ 1 .. m ], i -> [ Int( [ pd[2*i-1] ] ), Int( [ pd[2*i] ] ) ] * one );
    Ub := TriangulizedMat( NullspaceMat( P ) );
    ord3p := Part3prime( AQ.size / Size( GM ) ) * Part3prime( Size( Stabilizer( GM, Ub, OnSubspacesByCanonicalBasis ) ) );
    Ug := SubgroupNC( Qs, List( Ub, eltM ) );
    natU := NaturalHomomorphismByNormalSubgroupNC( Qs, Ug ); S := Image( natU );
    Zs := Image( natU, Mg );
    clist := List( [ 1 .. Length( CU ) ], i -> [ CU[i], "u", i - 1 ] );
    low := LowerOf( P );
    Append( clist, List( low, e -> [ CL[ e[1] ], e[2], Length( CU ) + e[1] - 1 ] ) );
    seen := [];
    for c in clist do
        R := c[1];
        if c[3] in seen then continue; fi;
        t1 := Tier1( R, P, ord3p, false );
        if t1[1] <> "res" then continue; fi;
        Add( seen, c[3] );
        Ec := Image( natU, PreImage( natM, R.Eb ) );
        NE := Normalizer( S, Ec );
        tt := First( GeneratorsOfGroup( NE ), g -> not g in Ec );
        cl := NamedChars( Ec );
        L := CharLattice( Ec, cl );
        bc := BestChains( L );
        ie := PositionProperty( L, y -> y = Ec );
        ch := ChainOf( L, bc, ie );
        nm := List( ch, X -> JoinStringsWithSeparator( cl[2]{ Filtered( [ 1 .. Length( cl[1] ) ], i -> cl[1][i] = X ) }, "=" ) );
        triv := List( [ 2 .. Length( ch ) ], j -> ForAll( GeneratorsOfGroup( ch[j] ), x -> Comm( x, tt ) in ch[j-1] ) );
        W := Omega( Centre( Ec ), 3, 1 );
        cW := SubgroupNC( W, List( GeneratorsOfGroup( W ), w -> Comm( w, tt ) ) );
        Say( "S", k, " ord3p ", ord3p, " cand ", c[3], " ", c[2], " |S:NE| ", Index( S, NE ), " |E|=3^", L3( Ec ), " |W|=3^", L3( W ),
             " |[W,t]|=3^", L3( cW ), " [W,t]<=Z ", IsSubset( Zs, cW ),
             " chain ", List( ch, L3 ), " names ", nm, " t trivial on factors ", triv,
             " c in: ", cl[2]{ Filtered( [ 1 .. Length( cl[1] ) ], i -> IsSubset( cl[1][i], cW ) ) } );
    od;
od;
Say( "# done" );
QUIT;
