# Timing of the parts of FS38_Candidates, and of a key-based variant (same list, same order?)
FS39_CandParts := function( S, acc )
    local p, ser, k, cands, i, q, Q, c, C, seenQ, x, t, t1, cls, pre;
    p := PrimePGroup( S );
    t := Runtime(); ser := RefinedLowerCentralSeries( S ); k := Position( ser, DerivedSubgroup( S ) ); acc.t_ser := acc.t_ser + Runtime() - t;
    cands := [];
    for i in [ k + 1 .. Length( ser ) ] do
        t := Runtime();
        if i = Length( ser ) then Q := S; q := fail;
        else q := NaturalHomomorphismByNormalSubgroup( S, ser[i] ); Q := Image( q ); fi;
        acc.t_nat := acc.t_nat + Runtime() - t;
        t := Runtime(); cls := ConjugacyClasses( Q ); acc.t_classes := acc.t_classes + Runtime() - t;
        acc.n_classes := acc.n_classes + Length( cls );
        seenQ := [];
        for c in cls do
            x := Representative( c );
            if Order( x ) <> p then continue; fi;
            t := Runtime(); C := Centralizer( c ); acc.t_cent := acc.t_cent + Runtime() - t;
            if Size( C ) = Size( Q ) then continue; fi;
            t := Runtime(); t1 := C in seenQ; acc.t_seenQ := acc.t_seenQ + Runtime() - t;
            if t1 then continue; fi;
            Add( seenQ, C );
            t := Runtime(); if q <> fail then C := PreImage( q, C ); fi; acc.t_pre := acc.t_pre + Runtime() - t;
            t := Runtime(); t1 := C in cands; acc.t_incands := acc.t_incands + Runtime() - t;
            if not t1 then Add( cands, C ); fi;
        od;
    od;
    acc.n_cands := acc.n_cands + Length( cands );
    return cands;
end;
# the key-based variant
FS39_CandidatesKeys := function( S )
    local p, ser, k, cands, keys, i, q, Q, c, C, seenQ, x, pcgsS, pcgsQ, kk;
    p := PrimePGroup( S );
    ser := RefinedLowerCentralSeries( S );
    k := Position( ser, DerivedSubgroup( S ) );
    cands := []; keys := []; pcgsS := Pcgs( S );
    for i in [ k + 1 .. Length( ser ) ] do
        if i = Length( ser ) then Q := S; q := fail;
        else q := NaturalHomomorphismByNormalSubgroup( S, ser[i] ); Q := Image( q ); fi;
        seenQ := []; pcgsQ := Pcgs( Q );
        for c in ConjugacyClasses( Q ) do
            x := Representative( c );
            if Order( x ) <> p then continue; fi;
            C := Centralizer( c );
            if Size( C ) = Size( Q ) then continue; fi;
            kk := FS38_SubgroupKey( pcgsQ, C );
            if kk in seenQ then continue; fi;
            AddSet( seenQ, kk );
            if q <> fail then C := PreImage( q, C ); fi;
            kk := FS38_SubgroupKey( pcgsS, C );
            if not kk in keys then AddSet( keys, kk ); Add( cands, C ); fi;
        od;
    od;
    return cands;
end;
out := FS39_PROF_OUT; PrintTo( out, "" );
for p in FS39_PROF_PICKS do
    x := GRPS39_CLASS_MATRIX[ p[2] ][ p[3] ][ p[4] ];
    desc := FS39_ParentDescendants( x );
    rng := [ p[5] .. Minimum( p[5] + p[6] - 1, Length( desc ) ) ];
    acc := rec( t_ser := 0, t_nat := 0, t_classes := 0, t_cent := 0, t_seenQ := 0, t_pre := 0, t_incands := 0, n_classes := 0, n_cands := 0 );
    t1 := 0; t2 := 0; same := 0;
    for i in rng do
        code := CodePcGroup( desc[i] );
        S := PcGroupCode( code, 3^9 );
        t := Runtime(); c1 := FS39_CandParts( S, acc ); t1 := t1 + Runtime() - t;
        S2 := PcGroupCode( code, 3^9 );
        t := Runtime(); c2 := FS39_CandidatesKeys( S2 ); t2 := t2 + Runtime() - t;
        # compare as lists of subgroups of the same group: exponent keys w.r.t. the two (equal) pcgs
        if List( c1, C -> FS38_SubgroupKey( Pcgs( S ), C ) ) = List( c2, C -> FS38_SubgroupKey( Pcgs( S2 ), C ) ) then same := same + 1; fi;
    od;
    AppendTo( out, "r", p[2], "c", p[3], " u", p[1], " parent ", p[4], " descendants ", rng[1], "-", rng[Length(rng)], ": FS38_Candidates (instrumented) ", Int( t1 / Length( rng ) ),
        " ms/group, key variant ", Int( t2 / Length( rng ) ), " ms/group, same list (same order) for ", same, " of ", Length( rng ), "\n" );
    for nm in RecNames( acc ) do AppendTo( out, "  ", nm, " ", Int( 10 * acc.( nm ) / Length( rng ) ) / 10.0, "\n" ); od;
od;
QUIT;
