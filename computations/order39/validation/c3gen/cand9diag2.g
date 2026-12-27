# Diagnostics for the tier-1 residue, part 2 (8 December 2026): for each residual candidate E of the U in a sample
# file, the subgroups R with N_S(E) <= R < S (the hypothesis of Lemma A*: none of them is F-essential), with their
# tier-1 verdict (CandData + Tier1), the r3z verdict (CandCheck) and group-side stability tests.
#   run: gap scripts/unit1a.g -c 'PORD := 2187; PID := 9131; SMP := "cand9j_2187_9131.smp";' validation/c3gen/cand9diag2.g
NSAMPLE := 0; WRITEDATA := false; NOQUIT := true; if IsBound( DTAG ) then TAG := DTAG; else TAG := "diag2"; fi;
Read( FS39_Path( "validation/c3gen/cand9.g" ) );
# is there a chain 1 = X_0 < ... < X_k = Ec of members of L with [X_i, t] <= X_{i-1}?
KstReach2 := function( L, Ec, t )
    local reach, i, j, T;
    L := ShallowCopy( L ); SortBy( L, Size );
    T := Group( t );
    reach := List( L, x -> false ); reach[1] := true;
    for i in [ 2 .. Length( L ) ] do
        for j in [ 1 .. i - 1 ] do
            if reach[j] and Size( L[j] ) < Size( L[i] ) and IsSubset( L[i], L[j] ) and IsSubset( L[j], CommutatorSubgroup( L[i], T ) ) then
                reach[i] := true; break;
            fi;
        od;
    od;
    return reach[ Length( L ) ];
end;
# group-side tests on R (normaliser NR): "Phi" (some tau centralises R/Phi(R)), "kst" (a chain of NamedChars)
GroupTests := function( RS, NR )
    local hq, taus, res, PhiR, L;
    hq := NaturalHomomorphismByNormalSubgroupNC( NR, RS );
    taus := List( Set( List( Filtered( AsList( Image( hq ) ), g -> Order( g ) = 3 ), g -> Set( [ g, g^2 ] ) ) ), x -> PreImagesRepresentative( hq, x[1] ) );
    PhiR := FrattiniSubgroup( RS );
    res := [];
    if ForAny( taus, t -> ForAll( GeneratorsOfGroup( RS ), e -> Comm( e, t ) in PhiR ) ) then Add( res, "Phi" ); fi;
    L := CharLattice( RS, NamedChars( RS ) );
    if ForAny( taus, t -> KstReach2( L, RS, t ) ) then Add( res, "kst" ); fi;
    return JoinStringsWithSeparator( res, "," );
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
        NEb := Normalizer( Qb, R.Eb );
        Say( "S", k, " aut3 ", aut3, " cand ", c[3], " ", c[2], " |E|=3^", LogInt( Size( Ec ), 3 ), " idx ", Index( NE, Ec ), " |S:NE| ", Index( S, NE ),
             " r ", R.r, " ab ", IsAbelian( Ec ), " exp ", Exponent( Ec ), " Z", LogInt( Size( Centre( Ec ) ), 3 ),
             " caseb-rank-excluded ", 3^R.r < ( 3 * Index( NE, Ec ) )^2, " r3 ", CandCheck( S, Ec, NE, Zs ) );
        ov := IntermediateSubgroups( Qb, NEb ).subgroups;
        for Rb in Concatenation( [ NEb ], ov ) do
            if Rb = Qb then continue; fi;
            ip := PositionProperty( CU, x -> x.Eb = Rb );
            Rd := CandData( Rb );
            if Rd.status = "dep" or Rd.status = "V" then tr := Tier1( Rd, P, ord3p, fail ); else tr := [ "drop", Rd.status ]; fi;
            RS := Image( natU, PreImage( natM, Rb ) );
            NR := Normalizer( S, RS );
            Say( "   R |R|=3^", LogInt( Size( RS ), 3 ), " |S:R| ", Index( S, RS ), " idx ", Index( NR, RS ), " inCU ", ip, " status ", Rd.status,
                 " t1 ", tr{[1,2]}, " r3 ", CandCheck( S, RS, NR, Zs ), " grp ", GroupTests( RS, NR ),
                 " rank ", LogInt( Index( RS, FrattiniSubgroup( RS ) ), 3 ), " Z", LogInt( Size( Centre( RS ) ), 3 ), " ab ", IsAbelian( RS ) );
        od;
    od;
od;
Say( "# done" );
QUIT;
