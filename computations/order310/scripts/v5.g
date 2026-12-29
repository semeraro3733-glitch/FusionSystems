#############################################################################
##  v5.g   the first filter for the items ( S, V_0 ) of the normal large case with |S/E| = 3 (notes6.md), fast version of v4.g:
##   * S is rewritten with a pcgs through the refined lower central series; the candidates C_S( xA/A ) containing V_0 (or, if S/E
##     acts on V_0 with one block J_3 and otherwise trivial blocks, the extra ones of Lemma V (b')) are computed by linear algebra along this series;
##   * the colour test (colour.g) before any automorphism group is computed;
##   * Aut( P ) only if some candidate is left or a 3'-automorphism of S may move E.
##
Read( Concatenation( GENDIR, "/v4.g" ) );;
Read( Concatenation( GENDIR, "/colour.g" ) );;
V5_Count := rec( groups := 0, contain := 0, classes := 0, extra := 0, module := 0, elab := 0, colour := 0, colour2 := 0, order := 0, open := 0, aut := 0, left := 0, autS := 0, autE := 0, onlyE := 0, v0inv := 0, r3 := 0, surv := 0, moveS := 0 );;
V5_Time := rec( adapt := 0, cands := 0, cheap := 0, module := 0, colour := 0, colour2 := 0, order := 0, aut := 0, S := 0, autS := 0, r3 := 0 );;

# S with a pcgs through the refined lower central series; returns rec( S, W, k0 := number of pcgs elements above S', n )
V5_Adapt := function( S, W )
    local ser, seq, i, g, pc, T, k0;
    ser := RefinedLowerCentralSeries( S ); seq := [];
    for i in [ 1 .. Length( ser ) - 1 ] do Add( seq, First( GeneratorsOfGroup( ser[i] ), g -> not g in ser[i+1] ) ); od;
    pc := PcgsByPcSequence( ElementsFamily( FamilyObj( S ) ), seq );
    T := PcGroupWithPcgs( pc );
    k0 := LogInt( Index( S, DerivedSubgroup( S ) ), 3 );
    return rec( S := T, W := Subgroup( T, List( GeneratorsOfGroup( W ), w -> PcElementByExponentsNC( Pcgs( T ), ExponentsOfPcElement( pc, w ) ) ) ), k0 := k0, n := Length( seq ) );
end;;

# the candidates C_S( x A_i / A_i ), A_i = < g_(i+1), ..., g_n >, i = k0 + 1 .. n, x^3 in A_i, x A_i not central; only those with W <= C or
# (W2 <> fail) W2 <= C, C not in E.  Lists are pruned with [ x, W ] <= A_i (resp. [ x, W2 ] <= A_i).
V5_Candidates := function( T, W, W2, E, k0, n )
    local g, tab, level, cls, i, e, x, new, y, C, lam, z, j, p, c0, gens, res, keys, key, wg, w2g, cent, ex, full, depthOK, inA, hasW, sub, A, a, l, m, C1;
    g := Pcgs( T ); res := []; keys := [];
    wg := GeneratorsOfGroup( W ); if W2 <> fail then w2g := GeneratorsOfGroup( W2 ); fi;
    inA := function( y, i ) return DepthOfPcElement( g, y ) > i; end;          # y in A_i
    # level k0: S/S' ; the elements x up to inversion with x^3 in S'
    cls := []; full := AsList( g );
    for e in Tuples( [ 0 .. 2 ], k0 ) do
        l := First( e, a -> a <> 0 ); if l = fail or l = 2 then continue; fi;
        x := Product( Filtered( [ 1 .. k0 ], j -> e[j] <> 0 ), j -> g[j]^e[j] );
        Add( cls, [ x, full, false ] );
    od;
    Add( cls, [ One( T ), full, true ] );
    for i in [ k0 .. n ] do
        if i > k0 then
            # from A_(i-1) to A_i: z = g_i
            new := [];
            for y in cls do
                x := y[1]; C := y[2];
                if y[3] then lam := []; else lam := List( C, c -> ExponentOfPcElement( g, Comm( x, c ), i ) ); fi;
                p := 0; for j in [ 1 .. Length( lam ) ] do if lam[j] <> 0 then p := j; fi; od;
                if p = 0 then
                    Add( new, [ x * g[i], C, false ] );
                    if y[3] then Add( new, y ); else Add( new, y ); Add( new, [ x * g[i]^2, C, false ] ); fi;
                else
                    c0 := C[p]; C1 := [];
                    for j in [ 1 .. Length( C ) ] do
                        if j <> p then
                            if lam[j] = 0 then Add( C1, C[j] ); elif lam[j] = lam[p] then Add( C1, C[j] * c0^2 ); else Add( C1, C[j] * c0 ); fi;
                        fi;
                    od;
                    Add( new, [ x, C1, false ] );
                fi;
            od;
            cls := new;
        fi;
        # prune: x^3 in A_i and [ x, W ] <= A_i (or [ x, W2 ] <= A_i)
        cls := Filtered( cls, function( y )
            if y[3] then return true; fi;
            if not inA( y[1]^3, i ) then return false; fi;
            if ForAll( wg, w -> inA( Comm( y[1], w ), i ) ) then return true; fi;
            return W2 <> fail and ForAll( w2g, w -> inA( Comm( y[1], w ), i ) );
        end );
        if i > k0 then
            for y in cls do
                if y[3] or Length( y[2] ) = n then continue; fi;
                C := SubgroupNC( T, y[2] );
                C := InducedPcgsByPcSequenceNC( g, y[2] );
                key := List( CanonicalPcgs( C ), c -> ExponentsOfPcElement( g, c ) );
                if not key in keys then
                    AddSet( keys, key ); C := GroupOfPcgs( CanonicalPcgs( C ) ); SetParent( C, T );
                    if C <> E and ( IsSubset( C, W ) or ( W2 <> fail and not IsSubset( E, C ) ) ) then Add( res, C ); fi;
                fi;
            od;
        fi;
    od;
    return res;
end;;
