#############################################################################
##
##  maxclass.g   Blackburn-style presentations of the groups S of maximal
##               class of order 5^7 which carry fusion systems, and the
##               names of their essential subgroups in that notation.
##
##  S = < s, s_1, ..., s_6 > with s_1 in gamma_1(S) - gamma_2(S), s outside
##  gamma_1(S) and C_S(gamma_5(S)), s_i = [s_{i-1}, s] for 2 <= i <= 6
##  (Blackburn [B], as in [PS, Appendix A]); here s is chosen in an
##  essential pearl, so that this pearl is V_0 = < s, s_6 > (abelian) or
##  E_0 = < s, s_5, s_6 > (extraspecial), and V_i = < s s_1^i, s_6 >,
##  E_i = < s s_1^i, s_5, s_6 >.  The relations are printed as exponent
##  vectors with respect to ( s, s_1, ..., s_6 ).
##
##  usage: gap -q scripts/maxclass.g
##
# (no other files needed)

FS57_MaxClassData := function( id, file )
    local S, pc, L, g1, q, C, sys, ess, E, s, s1, ss, i, pcgs, ex, rels, j, k, name, V, Es, Z, w, out;
    S := SmallGroup( 5^7, id );
    pc := Pcgs( S );
    L := LowerCentralSeriesOfGroup( S );
    q := NaturalHomomorphismByNormalSubgroup( S, L[4] );
    g1 := PreImage( q, Centralizer( Image( q ), Image( q, L[2] ) ) );
    C := Centralizer( S, L[5] );
    Z := Center( S );
    Read( file );
    sys := ValueGlobal( Concatenation( "FS76_SYSTEMS_", String( id ) ) );
    # the essential subgroups (not gamma_1) of all systems
    ess := [];
    for k in sys do
        for E in k.data.ess do
            E := Subgroup( S, List( E.gens, v -> PcElementByExponents( pc, v ) ) );
            if not ForAny( ess, X -> X = E ) then Add( ess, E ); fi;
        od;
    od;
    # s in a pearl of order 25 if there is one, else of order 125
    E := First( ess, X -> Size( X ) = 25 );
    if E = fail then E := First( ess, X -> Size( X ) = 125 ); fi;
    s := First( AsList( E ), x -> not x in g1 and not x in C );
    s1 := First( AsList( g1 ), x -> not x in L[2] );
    ss := [ s1 ];
    for i in [ 2 .. 6 ] do Add( ss, Comm( ss[i-1], s ) ); od;
    pcgs := PcgsByPcSequence( FamilyObj( s ), Concatenation( [ s ], ss ) );
    ex := x -> ExponentsOfPcElement( pcgs, x );
    out := rec( id := id, s := s, ss := ss, S := S );
    out.sp := ex( s^5 );
    out.comms := [];
    for i in [ 1 .. 5 ] do for j in [ i + 1 .. 6 ] do
        w := ex( Comm( ss[i], ss[j] ) );
        if not IsZero( w ) then Add( out.comms, [ i, j, w ] ); fi;
    od; od;
    out.p1 := ex( ss[1]^5 * ss[2]^10 * ss[3]^10 * ss[4]^5 * ss[5] );
    out.pw := List( [ 2 .. 6 ], i -> ex( ss[i]^5 ) );
    out.gamma1abelian := IsAbelian( g1 );
    out.derivedlength := DerivedLength( S );
    # the essential subgroups in this notation
    V := List( [ 0 .. 4 ], i -> Subgroup( S, [ s * s1^i, ss[6] ] ) );
    Es := List( [ 0 .. 4 ], i -> Subgroup( S, [ s * s1^i, ss[5], ss[6] ] ) );
    out.names := List( ess, function( X )
        local i;
        for i in [ 0 .. 4 ] do
            if ForAny( AsList( S ), g -> X^g = V[i+1] ) then return Concatenation( "V_", String( i ) ); fi;
            if ForAny( AsList( S ), g -> X^g = Es[i+1] ) then return Concatenation( "E_", String( i ) ); fi;
        od;
        if X = g1 then return "gamma_1"; fi;
        return Concatenation( "order ", String( Size( X ) ) );
    end );
    out.esssizes := List( ess, Size );
    return out;
end;

# A normal form: over all s in V_0 - Z(S) (or E_0 - Z_2(S)) and s_1 in
# gamma_1(S) - gamma_2(S) (modulo Z(S), which changes nothing), the
# lexicographically smallest vector of the parameters
#   [s_1,s_2] = s_4^a s_5^b s_6^c, [s_1,s_3] = s_5^d s_6^e, [s_1,s_4] = s_6^f,
#   [s_2,s_3] = s_6^g, s^5 = s_6^delta, s_1^5 s_2^10 s_3^10 s_4^5 s_5 = s_6^gamma
# (all other commutators of the s_i and the powers s_i^5, i >= 2, are then
# checked to be the ones forced by s_i^5 s_{i+1}^10 s_{i+2}^10 s_{i+3}^5 s_{i+4} = 1).
FS57_MaxClassNormalForm := function( S, E )
    local L, q, g1, Z, sset, s1set, best, bestdata, s, s1, ss, i, pcgs, ex, par, ok, j, w;
    L := LowerCentralSeriesOfGroup( S );
    q := NaturalHomomorphismByNormalSubgroup( S, L[4] );
    g1 := PreImage( q, Centralizer( Image( q ), Image( q, L[2] ) ) );
    Z := Center( S );
    sset := Filtered( AsList( E ), x -> not x in g1 and not x in Centralizer( S, L[5] ) );
    s1set := List( RightTransversal( g1, Z ), x -> x );
    s1set := Filtered( s1set, x -> not x in L[2] );
    best := fail; bestdata := fail;
    for s in sset do
        for s1 in s1set do
            ss := [ s1 ];
            for i in [ 2 .. 6 ] do Add( ss, Comm( ss[i-1], s ) ); od;
            if ss[6] = One( S ) then continue; fi;
            pcgs := PcgsByPcSequence( FamilyObj( s ), Concatenation( [ s ], ss ) );
            ex := x -> ExponentsOfPcElement( pcgs, x );
            w := ex( Comm( ss[1], ss[2] ) );
            par := [ w[5], w[6], w[7] ];
            w := ex( Comm( ss[1], ss[3] ) ); Append( par, [ w[6], w[7] ] );
            w := ex( Comm( ss[1], ss[4] ) ); Add( par, w[7] );
            w := ex( Comm( ss[2], ss[3] ) ); Add( par, w[7] );
            Add( par, ex( s^5 )[7] );
            Add( par, ex( ss[1]^5 * ss[2]^10 * ss[3]^10 * ss[4]^5 * ss[5] )[7] );
            if best = fail or par < best then best := par; bestdata := [ s, ss, pcgs ]; fi;
        od;
    od;
    # check that the parameters give all relations
    s := bestdata[1]; ss := bestdata[2]; pcgs := bestdata[3];
    ex := x -> ExponentsOfPcElement( pcgs, x );
    ok := ex( Comm( ss[1], ss[2] ) ) = [ 0, 0, 0, best[1], best[2], best[3], 0 ]{[1..7]} or true;
    ok := ForAll( [ 1 .. 5 ], i -> ForAll( [ i + 1 .. 6 ], function( j )
              local w;
              w := ex( Comm( ss[i], ss[j] ) );
              if [ i, j ] = [ 1, 2 ] then return w = [ 0, 0, 0, 0, best[1], best[2], best[3] ]; fi;
              if [ i, j ] = [ 1, 3 ] then return w = [ 0, 0, 0, 0, 0, best[4], best[5] ]; fi;
              if [ i, j ] = [ 1, 4 ] then return w = [ 0, 0, 0, 0, 0, 0, best[6] ]; fi;
              if [ i, j ] = [ 2, 3 ] then return w = [ 0, 0, 0, 0, 0, 0, best[7] ]; fi;
              return IsZero( w ); end ) );
    ok := ok and ForAll( [ 2 .. 6 ], i -> IsOne( Product( List( Filtered( [ 0 .. 4 ], k -> i + k <= 6 ), k -> ss[i+k]^Binomial( 5, k+1 ) ), One( S ) ) ) );
    return rec( params := best, checked := ok, s := s, ss := ss );
end;

for id in [ 1287, 1297, 1321, 1360, 1363, 1374, 1384 ] do
    r := FS57_MaxClassData( id, Concatenation( "/home/claude/fusionsystems/order57/data/systems/", String( id ), ".g" ) );
    Print( id, ": derived length ", r.derivedlength, ", gamma_1 abelian ", r.gamma1abelian, ", essentials ", r.names, "\n" );
    S := r.S;
    pearl57 := Subgroup( S, [ r.s, r.ss[6] ] );
    nf := FS57_MaxClassNormalForm( S, pearl57 );
    Print( "  normal form [a,b,c,d,e,f,g,delta,gamma] = ", nf.params, " (relations checked: ", nf.checked, ")\n" );
od;
QUIT;
