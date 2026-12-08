# Diagnostics for the tier-1 residue, part 3 (8 December 2026): for the residual candidates with T = 3^2, invariants
# of the four subgroups <t> of order 3 of T = N_S(E)/E (an element of order 4 induced on T by an automorphism of
# N_S(E) normalising E and Z pairs the four lines without fixed points, so lines with different invariants cannot
# be swapped).  Invariants: |C_W(t)| for W = Omega_1(Z(E)), Z(E), E/Phi(E), E; |[E, t]|, |[E, t] cap Z|.
#   run: gap scripts/unit1a.g -c 'PORD := 2187; PID := 6577; SMP := "cand9j_2187_6577.smp";' validation/c3gen/cand9diag3.g
NSAMPLE := 0; WRITEDATA := false; NOQUIT := true; if IsBound( DTAG ) then TAG := DTAG; else TAG := "diag3"; fi;
Read( FS39_Path( "validation/c3gen/cand9.g" ) );
L3 := x -> LogInt( Size( x ), 3 );
LineInv := function( Ec, NE, Zs, t )
    local O1, ZE, hF, EF, cE, ct;
    O1 := Omega( Centre( Ec ), 3, 1 ); ZE := Centre( Ec );
    hF := NaturalHomomorphismByNormalSubgroupNC( Ec, FrattiniSubgroup( Ec ) ); EF := Image( hF );
    cE := Centralizer( Ec, t );
    ct := Group( List( GeneratorsOfGroup( Ec ), e -> Comm( e, t ) ) );
    ct := NormalClosure( Ec, ct );
    return [ L3( Centralizer( O1, t ) ), L3( Centralizer( ZE, t ) ),
             L3( Filtered( AsList( EF ), x -> Image( hF, Comm( PreImagesRepresentative( hF, x ), t ) ) = One( EF ) ) ),
             L3( cE ), L3( ct ), L3( Intersection( ct, Zs ) ), L3( Intersection( ct, O1 ) ) ];
end;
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
    ord3p := Part3prime( AQ.size / Size( GM ) ) * Part3prime( Size( Stabilizer( GM, Ub, OnSubspacesByCanonicalBasis ) ) ); aut3 := ord3p = 1;
    Ug := SubgroupNC( Qs, List( Ub, eltM ) );
    natU := NaturalHomomorphismByNormalSubgroupNC( Qs, Ug ); S := Image( natU );
    Zs := Image( natU, Mg );
    ASAMP := fail; AUTN := [];
    clist := List( [ 1 .. Length( CU ) ], i -> [ CU[i], "u", i - 1 ] );
    low := LowerOf( P );
    Append( clist, List( low, e -> [ CL[ e[1] ], e[2], Length( CU ) + e[1] - 1 ] ) );
    seen := [];
    for c in clist do
        R := c[1];
        if c[3] in seen then continue; fi;
        t1 := Tier1( R, P, ord3p, fail );
        if t1[1] <> "res" then continue; fi;
        Add( seen, c[3] );
        Ec := Image( natU, PreImage( natM, R.Eb ) );
        NE := Normalizer( S, Ec );
        if Index( NE, Ec ) <> 9 or TypeOf( NE, Ec, 9 ) <> "3^2" then
            Say( "S", k, " cand ", c[3], " ", c[2], " idx ", Index( NE, Ec ), " (not 3^2)" ); continue;
        fi;
        hq := NaturalHomomorphismByNormalSubgroupNC( NE, Ec );
        lines := List( Set( List( Filtered( AsList( Image( hq ) ), g -> Order( g ) = 3 ), g -> Set( [ g, g^2 ] ) ) ), x -> PreImagesRepresentative( hq, x[1] ) );
        inv := List( lines, t -> LineInv( Ec, NE, Zs, t ) );
        Say( "S", k, " cand ", c[3], " ", c[2], " |E|=3^", L3( Ec ), " |S:NE| ", Index( S, NE ), " X1 ", X1Harmless( S, NE, Ec, Zs ),
             " inv ", inv, " pattern ", List( Collected( inv ), x -> x[2] ) );
    od;
od;
Say( "# done" );
QUIT;
