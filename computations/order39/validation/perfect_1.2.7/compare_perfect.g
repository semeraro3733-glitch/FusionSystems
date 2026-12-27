# FusionSystems 1.2.7: FS_PerfectCandidates takes the perfect subgroups of the perfect residuum D of G instead of
# those of G.  This script compares it with the previous version (perfect subgroups of G) on groups G = A x B and
# G = (A x B) : C built from small groups, for T a Sylow p-subgroup or a subgroup of one, and on every call of a
# Stage 2 run when FS_PERFECT_COMPARE is set (results compared up to N_G(T)-conjugacy).
FS_PerfectCandidatesOld := function( G, p, T )
    local perf, res, W, Y0, TY, subsU, U, g, Y, NU, NY, tr, n, Yn, R0, ints, M, H, pp;
    pp := Size( T );
    perf := Filtered( RepresentativesPerfectSubgroups( G ), Y -> Size( Y ) mod p = 0 and FS_PPart( Size( Y ), p ) <= pp );
    W := Normalizer( G, T );
    res := [];
    for Y0 in perf do
        TY := SylowSubgroup( Y0, p );
        subsU := Filtered( List( ConjugacyClassesSubgroups( T ), Representative ), U -> Size( U ) = Size( TY ) );
        subsU := Concatenation( List( subsU, U -> AsList( ConjugacyClassSubgroups( T, U ) ) ) );
        for U in subsU do
            g := RepresentativeAction( G, TY, U );
            if g = fail then continue; fi;
            Y := ConjugateSubgroup( Y0, g );
            NY := Normalizer( G, Y );
            NU := Normalizer( G, U );
            if Size( U ) = pp then tr := [ One( G ) ]; else tr := RightTransversal( NU, Intersection( NU, NY ) ); fi;
            for n in tr do
                if not IsSubset( NY, ConjugateSubgroup( T, n^-1 ) ) then continue; fi;
                Yn := ConjugateSubgroup( Y, n );
                R0 := ConjugateGroup( Intersection( NY, NU ), n );
                if not IsSubset( R0, T ) then continue; fi;
                if Size( R0 ) = Size( T ) then ints := [ T ]; else ints := Concatenation( [ T, R0 ], IntermediateSubgroups( R0, T ).subgroups ); fi;
                for M in ints do
                    H := ClosureGroup( Yn, M );
                    if FS_PPart( Size( H ), p ) <> pp then continue; fi;
                    if ForAny( res, K -> Size( K ) = Size( H ) and RepresentativeAction( W, K, H ) <> fail ) then continue; fi;
                    if HasStronglyPEmbeddedSubgroup( H, p ) then Add( res, H ); fi;
                od;
            od;
        od;
    od;
    return res;
end;
# the same lists up to N_G(T)-conjugacy
FS_SameUpToConj := function( G, T, L1, L2 )
    local W;
    W := Normalizer( G, T );
    return Length( L1 ) = Length( L2 ) and ForAll( L1, H -> ForAny( L2, K -> Size( K ) = Size( H ) and RepresentativeAction( W, H, K ) <> fail ) )
           and ForAll( L2, H -> ForAny( L1, K -> Size( K ) = Size( H ) and RepresentativeAction( W, H, K ) <> fail ) );
end;
FS_PERFECT_STATS := rec( calls := 0, compared := 0, mismatches := 0, oldms := 0, newms := 0, sizes := [] );
FS_PerfectCompare := function( G, p, T, label )
    local t, new, old, tn, to, ok;
    t := Runtime(); new := FS_PerfectCandidates( G, p, T ); tn := Runtime() - t;
    t := Runtime(); old := FS_PerfectCandidatesOld( G, p, T ); to := Runtime() - t;
    ok := FS_SameUpToConj( G, T, new, old );
    FS_PERFECT_STATS.compared := FS_PERFECT_STATS.compared + 1;
    if not ok then FS_PERFECT_STATS.mismatches := FS_PERFECT_STATS.mismatches + 1; fi;
    FS_PERFECT_STATS.oldms := FS_PERFECT_STATS.oldms + to; FS_PERFECT_STATS.newms := FS_PERFECT_STATS.newms + tn;
    Print( "#P ", label, ": |G| = ", Size( G ), ", |D| = ", Size( PerfectResiduum( G ) ), ", |T| = ", Size( T ), ": ", Length( new ), " candidates (new, ", tn, " ms), ",
           Length( old ), " (old, ", to, " ms), same: ", ok, "\n" );
    return ok;
end;
