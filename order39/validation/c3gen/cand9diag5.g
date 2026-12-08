# Diagnostics for the tier-1 residue, part 5 (8 December 2026).  For each candidate that tier 1 leaves over on the
# given U, the group forms of four proposed tests:
#  J    (E not normal, |S : N_S(E)| = 3): (t - 1)^2 = 0 on N/Phi(N), N = N_S(E), t in S \ N (with Aut(S) a 3-group
#       this makes Aut_F(N) a 3-group); also whether Z <= Phi(N).  For E normal and maximal, the same on E/Phi(E).
#  KOM  (tau in N_S(E) \ E): class(E) <= 2, [Agemo_1(E), tau] = 1 and [Omega_1(E), tau] <= Agemo_1(E) (then tau
#       stabilises 1 <= Agemo_1(E) <= Agemo_1(E) Omega_1(E) <= E); KOMd: the three factors checked directly.
#  MOV2 (E normal, W = Omega_1(Z(E))): some V = W cap X (X = Agemo_1(E), E', Phi(E), Agemo_1(Z(E))) with
#       [W, S] <= V <= Z(S).
#  REF  (E normal, T = C3, tau a transvection on W with centre c in Z): no element of the image of Stab_{G_M}(U)
#       on Z has determinant -1 and maps c to -c.
#   run: gap scripts/unit1a.g -c 'PORD := 2187; PID := 6054; SMP := "smp_diag_6054.txt";' validation/c3gen/cand9diag5.g
NSAMPLE := 0; WRITEDATA := false; NOQUIT := true; if IsBound( DTAG ) then TAG := DTAG; else TAG := "diag5"; fi;
Read( FS39_Path( "validation/c3gen/cand9.g" ) );
L3 := x -> LogInt( Size( x ), 3 );
f := InputTextFile( FS39_Path( Concatenation( "validation/c3gen/", SMP ) ) );
txt := ReadAll( f ); CloseStream( f );
txt := ReplacedString( txt, "\\\n", "" );
toks := SplitString( txt, " \n", " \n" );
pos := 1; tally := [];
while pos <= Length( toks ) do
    if toks[pos] <> "S" then pos := pos + 1; continue; fi;
    k := Int( toks[pos+1] ); pd := toks[pos+3]; nt := Int( toks[pos+4] );
    pos := pos + 5 + nt;
    t0 := Runtime();
    P := List( [ 1 .. m ], i -> [ Int( [ pd[2*i-1] ] ), Int( [ pd[2*i] ] ) ] * one );
    Ub := TriangulizedMat( NullspaceMat( P ) );
    StU := Stabilizer( GM, Ub, OnSubspacesByCanonicalBasis );
    ord3p := Part3prime( AQ.size / Size( GM ) ) * Part3prime( Size( StU ) );
    aut3 := ord3p = 1;
    prw := First( Combinations( [ 1 .. m ], 2 ), x -> RankMat( P{x} ) = 2 );
    # g P = P A_g: A_g acts on the Z-coordinates z = v P (row vectors) by z -> z A_g
    AZ := Group( Concatenation( [ IdentityMat( 2, F3 ) ], List( GeneratorsOfGroup( StU ), g -> P{prw}^-1 * ( g * P ){prw} ) ) );
    detok := ForAll( GeneratorsOfGroup( AZ ), A -> IsOne( DeterminantMat( A ) ) );
    Ug := SubgroupNC( Qs, List( Ub, eltM ) );
    natU := NaturalHomomorphismByNormalSubgroupNC( Qs, Ug ); S := Image( natU );
    Zs := Image( natU, Mg ); ZS := Centre( S );
    zco := z -> vecM( PreImagesRepresentative( natU, z ) ) * P;
    clist := List( [ 1 .. Length( CU ) ], i -> [ CU[i], "u", i - 1 ] );
    low := LowerOf( P );
    Append( clist, List( low, e -> [ CL[ e[1] ], e[2], Length( CU ) + e[1] - 1 ] ) );
    seen := [];
    for c in clist do
        R := c[1];
        if c[3] in seen then continue; fi;
        t1 := Tier1( R, P, ord3p, detok );
        if t1[1] <> "res" then continue; fi;
        Add( seen, c[3] );
        Ec := Image( natU, PreImage( natM, R.Eb ) );
        NE := Normalizer( S, Ec );
        nor := NE = S;
        tau := First( GeneratorsOfGroup( NE ), g -> not g in Ec );
        # J
        jt := "-"; zphi := "-";
        if not nor and Index( S, NE ) = 3 then
            tt := First( GeneratorsOfGroup( S ), g -> not g in NE );
            FN := FrattiniSubgroup( NE );
            jt := ForAll( GeneratorsOfGroup( NE ), x -> Comm( Comm( x, tt ), tt ) in FN );
            zphi := IsSubset( FN, Zs );
        elif nor and Index( S, Ec ) = 3 then
            FN := FrattiniSubgroup( Ec );
            jt := ForAll( GeneratorsOfGroup( Ec ), x -> Comm( Comm( x, tau ), tau ) in FN );
            zphi := IsSubset( FN, Zs );
        fi;
        # KOM
        cl2 := IsSubset( Centre( Ec ), DerivedSubgroup( Ec ) );
        Ag := Agemo( Ec, 3 ); Om := Omega( Ec, 3, 1 );
        ka := ForAll( GeneratorsOfGroup( Ag ), x -> IsOne( Comm( x, tau ) ) );
        ko := ForAll( GeneratorsOfGroup( Om ), x -> Comm( x, tau ) in Ag );
        AO := ClosureGroup( Ag, Om );
        ke := ForAll( GeneratorsOfGroup( Ec ), x -> Comm( x, tau ) in AO );
        kom := cl2 and ka and ko; komd := ka and ko and ke;
        # MOV2 and REF (E normal)
        mov2 := "-"; ref := "-"; trv := "-";
        W := Omega( Centre( Ec ), 3, 1 );
        if nor then
            cW := SubgroupNC( W, List( GeneratorsOfGroup( W ), w -> Comm( w, tau ) ) );
            mov2 := ForAny( [ Ag, DerivedSubgroup( Ec ), FrattiniSubgroup( Ec ), Agemo( Centre( Ec ), 3 ) ],
                            X -> IsSubset( X, cW ) and IsSubset( ZS, Intersection( W, X ) ) );
            if Index( NE, Ec ) = 3 then
                trv := Size( cW );
                if Size( cW ) = 3 and IsSubset( Zs, cW ) then
                    zc := zco( First( GeneratorsOfGroup( cW ), x -> not IsOne( x ) ) );
                    ref := not ForAny( AsList( AZ ), A -> DeterminantMat( A ) = -one and zc * A = -zc );
                fi;
            fi;
        fi;
        key := Concatenation( "n", String( nor ), "i", String( Index( NE, Ec ) ), "o", String( L3( Ec ) ), "a", String( aut3 ),
                              "d", String( detok ), " J=", String( jt ), " KOM=", String( kom ), " KOMd=", String( komd ),
                              " MOV2=", String( mov2 ), " REF=", String( ref ) );
        Add( tally, key );
        Say( "S", k, " ord3p ", ord3p, " detok ", detok, " cand ", c[3], " ", c[2], " normal ", nor, " |S:E| ", Index( S, Ec ),
             " |NE:E| ", Index( NE, Ec ), " |E|=3^", L3( Ec ), " class<=2 ", cl2, " |Ag|=3^", L3( Ag ), " |Om|=3^", L3( Om ),
             " J ", jt, " Z<=Phi ", zphi, " KOM ", kom, " (", ka, ko, ke, ") KOMd ", komd, " MOV2 ", mov2,
             " |[W,t]| ", trv, " REF ", ref, " |AZ| ", Size( AZ ), " (", Runtime() - t0, " ms)" );
    od;
od;
Say( "# tally: ", Collected( tally ) );
Say( "# done" );
QuitGap();
