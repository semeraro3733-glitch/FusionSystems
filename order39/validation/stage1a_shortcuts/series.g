# For the candidates that reach the chain step: the cost of each base subgroup of FS38_CharList, and
# how often the stability kernel of a single cheap characteristic series already rejects
# (the kernel of FS38_StabilityKernel through the consecutive terms; a rejection is valid by the
# lemma in radical_chains.g, and the radical test would reject such a candidate as well).
FS39_SeriesPairs := function( E, ser )
    local L, pairs, i;
    L := Filtered( ser, U -> Size( U ) > 1 and Size( U ) < Size( E ) );
    L := Concatenation( [ TrivialSubgroup( E ) ], Reversed( SortedList( L, function( a, b ) return Size( a ) > Size( b ); end ) ), [ E ] );
    L := DuplicateFreeList( L );
    SortBy( L, Size );
    pairs := [];
    for i in [ 2 .. Length( L ) ] do Add( pairs, [ L[i-1], L[i] ] ); od;
    return pairs;
end;
FS39_SeriesRun := function( S, acc )
    local seenkeys, pcgsS, Ec, N, idx, type, Phi, key, g, charsE, pairs, C, t, E1, nm, ser, rej, full, x, F;
    if Index( S, Centre( S ) ) <= 9 then return; fi;
    seenkeys := []; pcgsS := Pcgs( S );
    for Ec in FS38_Candidates( S ) do
        if Size( Ec ) <= 3 or IsCyclic( Ec ) or IsElementaryAbelian( Ec ) then continue; fi;
        N := Normalizer( S, Ec ); if N = Ec then continue; fi;
        idx := Index( N, Ec );
        if idx = 3 then type := "C3"; else type := FS38_SylowType( Image( NaturalHomomorphismByNormalSubgroup( N, Ec ) ) ); fi;
        if type = fail then continue; fi;
        Phi := FrattiniSubgroup( Ec );
        if Index( Ec, Phi ) < idx^2 then continue; fi;
        if not FS38_FaithfulOnFrattiniQuotient( N, Ec, Phi ) then continue; fi;
        key := FS38_SubgroupKey( pcgsS, Ec );
        if key in seenkeys then continue; fi;
        for g in RightTransversal( S, N ) do AddSet( seenkeys, FS38_SubgroupKey( pcgsS, ConjugateSubgroup( Ec, g ) ) ); od;
        if Size( Ec ) <= 729 then continue; fi;
        acc.n := acc.n + 1;
        # the full chain step as in FS38_Cheap: rejected?
        charsE := FS38_CharList( Ec ); pairs := FS38_CoveringPairs( Ec, charsE );
        full := FS38_ExtraOrderTest( Ec, pairs, type ) or not IsSubset( Ec, FS38_StabilityKernel( N, pairs, Ec ) ) or FS38_ExtraRadicalTest( N, Ec, charsE );
        if full then acc.full_rej := acc.full_rej + 1; fi;
        # cost of the base subgroups on a fresh copy
        E1 := Group( GeneratorsOfGroup( Ec ) );
        for nm in [ "Z", "Phi", "D", "Agemo", "LCS", "UCS", "OmegaZ", "ZPhi", "CD", "PCS" ] do
            t := Runtime();
            if nm = "Z" then x := Centre( E1 );
            elif nm = "Phi" then x := FrattiniSubgroup( E1 );
            elif nm = "D" then x := DerivedSubgroup( E1 );
            elif nm = "Agemo" then x := Agemo( E1, 3 );
            elif nm = "LCS" then x := LowerCentralSeriesOfGroup( E1 );
            elif nm = "UCS" then x := UpperCentralSeriesOfGroup( E1 );
            elif nm = "OmegaZ" then x := Omega( Centre( E1 ), 3 );
            elif nm = "ZPhi" then x := Centre( FrattiniSubgroup( E1 ) );
            elif nm = "CD" then x := Centralizer( E1, DerivedSubgroup( E1 ) );
            elif nm = "PCS" then x := PCentralSeries( E1, 3 );
            fi;
            acc.( Concatenation( "t_", nm ) ) := acc.( Concatenation( "t_", nm ) ) + Runtime() - t;
        od;
        # single series: does its stability kernel reject?
        for nm in [ "UCS", "LCS", "PCS", "UCS+LCS" ] do
            t := Runtime();
            if nm = "UCS" then ser := UpperCentralSeriesOfGroup( Ec ); pairs := FS39_SeriesPairs( Ec, ser );
            elif nm = "LCS" then ser := LowerCentralSeriesOfGroup( Ec ); pairs := FS39_SeriesPairs( Ec, ser );
            elif nm = "PCS" then ser := PCentralSeries( Ec, 3 ); pairs := FS39_SeriesPairs( Ec, ser );
            else pairs := FS38_CoveringPairs( Ec, Filtered( DuplicateFreeList( Concatenation( UpperCentralSeriesOfGroup( Ec ), LowerCentralSeriesOfGroup( Ec ) ) ), U -> Size( U ) > 1 and Size( U ) < Size( Ec ) ) );
            fi;
            rej := not IsSubset( Ec, FS38_StabilityKernel( N, pairs, Ec ) );
            acc.( Concatenation( "k_", nm ) ) := acc.( Concatenation( "k_", nm ) ) + Runtime() - t;
            if rej then
                acc.( Concatenation( "rej_", nm ) ) := acc.( Concatenation( "rej_", nm ) ) + 1;
                if not full then Error( "a single series rejects, the full chain step does not" ); fi;
            fi;
        od;
    od;
end;
out := FS39_PROF_OUT; PrintTo( out, "" );
for p in FS39_PROF_PICKS do
    x := GRPS39_CLASS_MATRIX[ p[2] ][ p[3] ][ p[4] ];
    desc := FS39_ParentDescendants( x );
    rng := [ p[5] .. Minimum( p[5] + p[6] - 1, Length( desc ) ) ];
    acc := rec( n := 0, full_rej := 0 );
    for nm in [ "Z", "Phi", "D", "Agemo", "LCS", "UCS", "OmegaZ", "ZPhi", "CD", "PCS" ] do acc.( Concatenation( "t_", nm ) ) := 0; od;
    for nm in [ "UCS", "LCS", "PCS", "UCS+LCS" ] do acc.( Concatenation( "k_", nm ) ) := 0; acc.( Concatenation( "rej_", nm ) ) := 0; od;
    for i in rng do FS39_SeriesRun( desc[i], acc ); od;
    AppendTo( out, "r", p[2], "c", p[3], " u", p[1], " parent ", p[4], " descendants ", rng[1], "-", rng[Length(rng)], ": ", acc, "\n" );
od;
QUIT;
