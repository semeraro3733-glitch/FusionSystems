# fine profile of the chain step of FS38_Cheap (shortcuts on): time of CharList, CoveringPairs,
# ExtraOrderTest, StabilityKernel, ExtraRadicalTest, split by type, with outcomes
FT := rec();
FTadd := function( nm, v ) if not IsBound( FT.( nm ) ) then FT.( nm ) := 0; fi; FT.( nm ) := FT.( nm ) + v; end;
FT_type := "?";
_CL := FS38_CharList; _CP := FS38_CoveringPairs; _OT := FS38_ExtraOrderTest; _SK := FS38_StabilityKernel; _RT := FS38_ExtraRadicalTest;
FS38_CharList := function( X ) local t, r; t := Runtime(); r := _CL( X ); FTadd( "t_charlist", Runtime() - t ); FTadd( "n_charlist", 1 ); FTadd( "n_chars", Length( r ) ); return r; end;
FS38_CoveringPairs := function( X, c ) local t, r; t := Runtime(); r := _CP( X, c ); FTadd( "t_pairs", Runtime() - t ); FTadd( "n_pairs", Length( r ) ); return r; end;
FS38_ExtraOrderTest := function( E, pairs, type ) local t, r; FT_type := type; t := Runtime(); r := _OT( E, pairs, type ); FTadd( Concatenation( "t_order_", type ), Runtime() - t );
    FTadd( Concatenation( "n_order_", type ), 1 ); if r then FTadd( Concatenation( "rej_order_", type ), 1 ); fi; return r; end;
FS38_StabilityKernel := function( N, pairs, E... ) local t, r; t := Runtime(); r := CallFuncList( _SK, Concatenation( [ N, pairs ], E ) ); FTadd( Concatenation( "t_kernel_", FT_type ), Runtime() - t );
    FTadd( Concatenation( "n_kernel_", FT_type ), 1 ); if Length( E ) > 0 and not IsSubset( E[1], r ) then FTadd( Concatenation( "rej_kernel_", FT_type ), 1 ); fi; return r; end;
FS38_ExtraRadicalTest := function( N, E, c ) local t, r; t := Runtime(); r := _RT( N, E, c ); FTadd( Concatenation( "t_radical_", FT_type ), Runtime() - t );
    FTadd( Concatenation( "n_radical_", FT_type ), 1 ); if r then FTadd( Concatenation( "rej_radical_", FT_type ), 1 ); fi; return r; end;
out := FS39_FINE3_OUT; PrintTo( out, "" );
for p in FS39_FINE3_PICKS do
    x := GRPS39_CLASS_MATRIX[ p[2] ][ p[3] ][ p[4] ];
    desc := FS39_ParentDescendants( x );
    rng := [ p[5] .. Minimum( p[5] + p[6] - 1, Length( desc ) ) ];
    FT := rec(); FS38_ResetTimers();
    t := Runtime();
    for i in rng do r := FS39_CheapPlain( desc[i] ); od;
    t := Runtime() - t;
    AppendTo( out, "r", p[2], "c", p[3], " u", p[1], " parent ", p[4], " descendants ", rng[1], "-", rng[Length(rng)], ": ", Int( t / Length( rng ) ), " ms per group\n  FS38 timers per group:" );
    for nm in RecNames( FS38_Timers ) do AppendTo( out, " ", nm, "=", Int( FS38_Timers.( nm ) / Length( rng ) ) ); od;
    AppendTo( out, "\n  fine (totals):" );
    for nm in SortedList( RecNames( FT ) ) do AppendTo( out, " ", nm, "=", FT.( nm ) ); od;
    AppendTo( out, "\n" );
od;
QUIT;
