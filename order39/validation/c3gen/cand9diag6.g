# Diagnostics for the tier-1 residue, part 6 (8 December 2026).  For each candidate that tier 1 leaves over on the
# given U: the r3zlib verdict (CandCheck), and for E normal with T = C3 and tau a transvection on W = Omega_1(Z(E))
# with centre c in Z, the conditions of the X2 exception separately, over a Sylow 2-subgroup P2 of Stab_{Aut(S)}(E):
#   rZ   elements of P2 acting on Z with determinant -1 and c -> -c (the tier-1 test X2e/REF uses the image of all of
#        Stab_{G_M}(U) on Z instead);
#   rW   those that also act on W as an involution with |[W, z]| = 9;
#   rWt  those that also commute with tau on W (all conditions: the exception holds iff rWt > 0).
# Also whether the image of Stab_{G_M}(U) on Z has a reflection of c at all (REF of cand9diag5.g).
#   run: gap scripts/unit1a.g -c 'PORD := 2187; PID := 6490; SMP := "smp_diag_6490.txt";' validation/c3gen/cand9diag6.g
NSAMPLE := 0; WRITEDATA := false; NOQUIT := true; if IsBound( DTAG ) then TAG := DTAG; else TAG := "diag6"; fi;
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
    ASAMP := fail; AUTN := [];
    for c in clist do
        R := c[1];
        if c[3] in seen then continue; fi;
        t1 := Tier1( R, P, ord3p, detok );
        if t1[1] <> "res" then continue; fi;
        Add( seen, c[3] );
        Ec := Image( natU, PreImage( natM, R.Eb ) );
        NE := Normalizer( S, Ec );
        nor := NE = S;
        cc := CandCheck( S, Ec, NE, Zs );
        # the kst chain, with names where the member is a named characteristic subgroup
        clx := NamedChars( Ec ); Lx := CharLattice( Ec, clx ); bcx := BestChains( Lx );
        chx := ChainOf( Lx, bcx, PositionProperty( Lx, y -> y = Ec ) );
        tau0 := First( GeneratorsOfGroup( NE ), g -> not g in Ec );
        chs := List( [ 2 .. Length( chx ) ], function( j )
            local nm, i, hj, triv;
            i := PositionProperty( clx[1], y -> y = chx[j] );
            if i <> fail then nm := clx[2][i]; elif chx[j] = Ec then nm := "E"; else nm := "?"; fi;
            hj := NaturalHomomorphismByNormalSubgroupNC( NE, chx[j-1] );
            triv := ForAll( GeneratorsOfGroup( chx[j] ), x -> Comm( x, tau0 ) in chx[j-1] );
            return Concatenation( nm, String( L3( chx[j] ) ), "(", String( triv ), ")" );
        end );
        x2 := "-";
        if nor and Index( S, Ec ) = 3 then
            tau := First( GeneratorsOfGroup( S ), g -> not g in Ec );
            W := Omega( Centre( Ec ), 3, 1 ); pw := Pcgs( W );
            tm := List( pw, x -> ExponentsOfPcElement( pw, x^tau ) ) * one; I := tm^0;
            if RankMat( tm - I ) = 1 then
                cv := First( TriangulizedMat( tm - I ), v -> not IsZero( v ) );
                Zb := List( Pcgs( Zs ), x -> ExponentsOfPcElement( pw, x ) ) * one;
                if RankMat( Concatenation( Zb, [ cv ] ) ) > RankMat( Zb ) then
                    x2 := "cnotinZ";
                else
                    # the image of Stab_{G_M}(U) on Z: a reflection of c?
                    zc := zco( PcElementByExponents( pw, cv ) );
                    refl := ForAny( AsList( AZ ), A -> DeterminantMat( A ) = -one and zc * A = -zc );
                    P2 := GetP2( S, NE, Ec, Zs );
                    rZ := 0; rW := 0; rWt := 0;
                    for a in AsList( P2 ) do
                        A := List( pw, x -> ExponentsOfPcElement( pw, Image( a, x ) ) ) * one;
                        zz := List( Zb, v -> SolutionMat( Zb, v * A ) );
                        if DeterminantMat( zz ) <> -one or cv * A <> -cv then continue; fi;
                        rZ := rZ + 1;
                        if A^2 <> I or RankMat( A - I ) <> 2 then continue; fi;
                        rW := rW + 1;
                        if A * tm <> tm * A then continue; fi;
                        rWt := rWt + 1;
                    od;
                    x2 := Concatenation( "refl=", String( refl ), " |P2|=", String( Size( P2 ) ), " rZ=", String( rZ ),
                                         " rW=", String( rW ), " rWt=", String( rWt ), " dimW=", String( L3( W ) ) );
                fi;
            else
                x2 := Concatenation( "rank(t-1 on W)=", String( RankMat( tm - I ) ) );
            fi;
        fi;
        key := Concatenation( "n", String( nor ), "i", String( Index( NE, Ec ) ), "o", String( L3( Ec ) ), "a", String( aut3 ),
                              " ", cc[1], " ", cc[2] );
        Add( tally, key );
        Say( "S", k, " ord3p ", ord3p, " detok ", detok, " cand ", c[3], " ", c[2], " normal ", nor, " |S:E| ", Index( S, Ec ),
             " |NE:E| ", Index( NE, Ec ), " |E|=3^", L3( Ec ), " CandCheck ", cc, " chain ", JoinStringsWithSeparator( chs, "<" ), " X2 ", x2, " (", Runtime() - t0, " ms)" );
    od;
od;
Say( "# tally: ", Collected( tally ) );
Say( "# done" );
QuitGap();
