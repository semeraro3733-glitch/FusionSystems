#############################################################################
##
##  wtest.g    A necessary condition for essential subgroups (the W-test), used before the automizer candidates.
##
##  LEMMA.  Let F be a saturated fusion system on S, E a fully normalized F-essential subgroup, T = Out_S(E) = N_S(E)/E
##  and L = O^{p'}(Out_F(E)).  Suppose that
##     (a) T is elementary abelian of order at least p^2, or
##     (b) |T| = p and L is not p-soluble.
##  Let W <= Z(E) be a characteristic subgroup of E and 1 = W_0 < W_1 < ... < W_n = W a series of characteristic
##  subgroups of E.  If g in N_S(E) acts trivially on all factors W_i/W_{i-1}, then g centralizes W.
##
##  PROOF.  Out_F(E) acts on W and on the W_i, as W <= Z(E).  It has a strongly p-embedded subgroup, so O_p(Out_F(E)) = 1,
##  and L has one too (Frattini argument), with O_p(L) = 1.
##  L/O_{p'}(L) is a non-abelian simple group.  In case (a) this is the classification of the groups with a strongly
##  p-embedded subgroup and p-rank at least 2 [GLS3, 7.6.1, 7.6.2]; the two groups in the list which are not simple,
##  Aut(SL_2(8)) for p = 3 and Aut(Sz(32)) for p = 5, have Sylow p-subgroups which are not abelian.  In case (b) let N be a
##  minimal normal subgroup of X = L/O_{p'}(L).  Then p divides |N|, as O_{p'}(X) = 1.  If |N| = p, then C_X(N) = N by
##  Burnside's theorem, and X is p-soluble, a contradiction.  So N is simple, X/N is a p'-group and X = O^{p'}(X) = N.
##  L is perfect: L/L' is a p-group as L = O^{p'}(L), and it is a p'-group as L = L' O_{p'}(L).
##  Let D be the kernel of L on the product of all factors W_i/W_{i-1}, a normal subgroup of L.  The image of g in T lies
##  in D.  If this image is not trivial, then L = D O_{p'}(L), as L/O_{p'}(L) is simple.  D acts on W as a p-group, so
##  that O^p(D) centralizes W.  L/O^p(D) is the product of the normal p-subgroup D/O^p(D) and a normal p'-subgroup, so
##  D/O^p(D) is a quotient of the perfect group L, and D = O^p(D) centralizes W.
##
##  Case (b): Out_F(E) is faithful on E/Phi(E).  If L is p-soluble, then by Theorem B of Hall and Higman an element t of
##  order p has minimal polynomial (X-1)^p on E/Phi(E), or (X-1)^(p-1) if p is a Fermat prime.  So L is not
##  p-soluble if (t-1)^m = 0 on E/Phi(E), where m = p-2 if p is a Fermat prime, and m = p-1 otherwise.  For p = 3 this never
##  helps (m = 1), and the test is used for elementary abelian T of order at least 9 only.
##
##  FSW_Test( p, E, N, chars, coveringPairs, stabilityKernel ): true if E passes, false if E is excluded.
##     N = N_S(E); chars: characteristic subgroups of E; stabilityKernel( N, coveringPairs( W, sub ) ): the elements of N
##     which act trivially on the factors of all chains of subgroups sub in W (functions of the pipeline).
##
FSW_Test := function( p, E, N, chars, coveringPairs, stabilityKernel )
    local Z, W, sub, K, Phi, c, m, k;
    if Size( N ) = p*Size( E ) then
        m := p-1;
        if p-1 = 2^Log2Int( p-1 ) then m := p-2; fi;
        if m <= 1 then return true; fi;
        Phi := FrattiniSubgroup( E ); c := E;
        for k in [ 1 .. m ] do c := ClosureGroup( Phi, CommutatorSubgroup( c, N ) ); od;
        if Size( c ) > Size( Phi ) then return true; fi;
    elif not IsElementaryAbelian( N / E ) then
        return true;
    fi;
    Z := Center( E );
    for W in Concatenation( [ Z ], Filtered( chars, U -> Size( U ) < Size( Z ) and IsSubset( Z, U ) ) ) do
        sub := Filtered( chars, U -> Size( U ) < Size( W ) and IsSubset( W, U ) );
        if sub = [] then continue; fi;
        K := stabilityKernel( N, coveringPairs( W, sub ) );
        if not IsSubset( Centralizer( N, W ), K ) then return false; fi;
    od;
    return true;
end;
