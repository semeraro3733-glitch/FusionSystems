# compare_seed2.g (15 December 2026): the systems of the seed-2 rerun of p3.20223 (validation/p3_20223/rerun_seed2.g,
# run by helper B) against the stored systems of the seed-1 run (data/systems/p3.20223.g).
#
# Helper B found the same number of systems (78) and, as multisets, the same descriptions except in 8 of them, where
# the group Out_F(E) of one essential subgroup (3^8 with |Z| = 9) has another name with the same order.  The names
# come from StructureDescription, which depends on how the group is given (here the image of Aut_F(E) in a model of
# Out(E), which depends on the random sources), so isomorphic groups can get different names.
#
# This file compares the two runs without the names: the key of a description is its text with the names of
# Out_F(S) and of the groups Out_F(E) left out and the essential subgroups sorted.  For every key whose full
# descriptions do not agree (as multisets) between the runs, the systems of both runs with that key are rebuilt
# from their data on one group S (FS39_SystemFromData of scripts/stage2.g) and compared by IsomorphismFusionSystems
# of the package; the result is a bijection by isomorphism, if there is one.
#
#   run (in order39; P2 = the path of the seed-2 systems file, systems_20223_seed2.g):
#   gap -q -b -o 6g validation/p3_20223/compare_seed2.g -c 'FS39_CompareSeed2( "P2" ); QUIT;' < /dev/null > OUT
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
SetInfoLevel( InfoFusionSystems, 0 );

# the description without the names of the groups: "|Out_F(S)| = n (NAME)" becomes "|Out_F(S)| = n", every
# "Out_F(E) = NAME of order m" becomes "Out_F(E) of order m"; the essential subgroups are sorted
FS39_CS_Key := function( desc )
    local pos, head, tail, ess, Strip, p;
    Strip := function( s )
        local res, q, q2;
        res := "";
        while true do
            q := PositionSublist( s, "Out_F(E) = " );
            if q = fail then Append( res, s ); return res; fi;
            q2 := PositionSublist( s, " of order ", q );
            if q2 = fail then Error( "no order after Out_F(E) in ", s ); fi;
            Append( res, s{ [ 1 .. q + 7 ] } );
            s := s{ [ q2 .. Length( s ) ] };
        od;
    end;
    pos := PositionSublist( desc, "; essentials: " );
    if pos = fail then return [ desc, [] ]; fi;
    head := desc{ [ 1 .. pos - 1 ] };
    p := Position( head, '(' );
    if p <> fail then head := NormalizedWhitespace( head{ [ 1 .. p - 1 ] } ); fi;
    tail := desc{ [ pos + 14 .. Length( desc ) ] };
    ess := SortedList( List( SplitString( Strip( tail ), ";" ), NormalizedWhitespace ) );
    return [ head, ess ];
end;

FS39_CompareSeed2 := function( path2 )
    local code, line, S, L1, L2, k1, k2, keys, diff, key, i1, i2, F1, F2, M, t, Match, bij, allok, i, j, nchk, d1, d2;
    t := Runtime();
    code := fail;
    for line in SplitString( StringFile( FS39_Path( "data/stage1a/p3/u2111_codes.txt" ) ), "\n" ) do
        if StartsWith( line, "20223;" ) then code := Int( SplitString( line, ";" )[5] ); fi;
    od;
    if code = fail then Error( "no code for p3.20223" ); fi;
    Read( FS39_Path( "data/systems/p3.20223.g" ) );
    L1 := ShallowCopy( ValueGlobal( "FS39_SYSTEMS" ) );
    Read( path2 );
    L2 := ShallowCopy( ValueGlobal( "P3_SYSTEMS" ) );
    Print( "#C code of p3.20223 from data/stage1a/p3/u2111_codes.txt; the code in the seed-2 file is the same: ",
           ValueGlobal( "P3_CODE" ) = code, "\n" );
    S := PcGroupCode( code, FS39_ORDER );
    Print( "#C seed 1 (data/systems/p3.20223.g): ", Length( L1 ), " systems; seed 2: ", Length( L2 ), " systems\n" );
    d1 := List( L1, r -> r.desc ); d2 := List( L2, r -> r.desc );
    Print( "#C the full descriptions agree as multisets: ", SortedList( d1 ) = SortedList( d2 ), "\n" );
    k1 := List( d1, FS39_CS_Key ); k2 := List( d2, FS39_CS_Key );
    Print( "#C the keys (names of Out_F(S) and Out_F(E) left out) agree as multisets: ", SortedList( k1 ) = SortedList( k2 ), "\n" );
    keys := Set( Concatenation( k1, k2 ) );
    diff := Filtered( keys, key ->
        SortedList( d1{ Filtered( [ 1 .. Length( L1 ) ], i -> k1[i] = key ) } ) <>
        SortedList( d2{ Filtered( [ 1 .. Length( L2 ) ], i -> k2[i] = key ) } ) );
    Print( "#C ", Length( keys ), " keys; ", Length( diff ), " of them with descriptions that differ between the runs\n" );
    # a bijection between [1..n] and [1..n] inside the boolean matrix M, by backtracking (n is small)
    Match := function( M )
        local n, used, res, rec_;
        n := Length( M ); used := List( [ 1 .. n ], j -> false ); res := [];
        rec_ := function( i )
            local j;
            if i > n then return true; fi;
            for j in [ 1 .. n ] do
                if not used[j] and M[i][j] then
                    used[j] := true; res[i] := j;
                    if rec_( i + 1 ) then return true; fi;
                    used[j] := false;
                fi;
            od;
            return false;
        end;
        if rec_( 1 ) then return res; fi;
        return fail;
    end;
    allok := true; nchk := 0;
    for key in diff do
        i1 := Filtered( [ 1 .. Length( L1 ) ], i -> k1[i] = key );
        i2 := Filtered( [ 1 .. Length( L2 ) ], i -> k2[i] = key );
        Print( "#C key ", Position( keys, key ), ": seed-1 systems ", i1, ", seed-2 systems ", i2, "\n" );
        for i in i1 do Print( "#C   seed 1 #", i, ": ", d1[i], "\n" ); od;
        for j in i2 do Print( "#C   seed 2 #", j, ": ", d2[j], "\n" ); od;
        if Length( i1 ) <> Length( i2 ) then
            allok := false; Print( "#C   NOT THE SAME NUMBER OF SYSTEMS\n" ); continue;
        fi;
        F1 := List( i1, i -> FS39_SystemFromData( S, L1[i].data ) );
        F2 := List( i2, j -> FS39_SystemFromData( S, L2[j].data ) );
        M := List( [ 1 .. Length( F1 ) ], a -> List( [ 1 .. Length( F2 ) ], b -> IsomorphismFusionSystems( F1[a], F2[b] ) <> fail ) );
        nchk := nchk + Length( F1 ) * Length( F2 );
        Print( "#C   isomorphism matrix (rows seed 1, columns seed 2): ", M, " (", Runtime() - t, " ms so far)\n" );
        bij := Match( M );
        if bij = fail then
            allok := false; Print( "#C   NO BIJECTION BY ISOMORPHISM\n" );
        else
            Print( "#C   bijection: ", List( [ 1 .. Length( i1 ) ], a -> [ i1[a], i2[bij[a]] ] ), "\n" );
        fi;
    od;
    Print( "#C RESULT: ", Length( L1 ), " and ", Length( L2 ), " systems; keys agree: ", SortedList( k1 ) = SortedList( k2 ),
           "; every key with differing descriptions has a bijection by isomorphism: ", allok, " (", Length( diff ), " keys, ",
           nchk, " isomorphism tests, ", Runtime() - t, " ms)\n" );
end;
