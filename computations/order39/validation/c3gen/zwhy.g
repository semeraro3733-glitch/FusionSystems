# For each Stage 1a candidate past the cheap tests (as in killprobe.g): which named characteristic subgroup equals
# Z = P_2(S), the Mov chain for normal candidates, and |Omega_1(Z(E))| (8 December 2026).
#   o<log3|E|>i<idx>n<normal><type>:<names of char subgroups equal to Z or "->Mov:<chain>">:w<log3 |Omega_1(Z(E))|>
#   For candidates with no such chain ("-"): a chain of characteristic subgroups of E inside Omega_1(Z(E)) with factors of
#   order <= 27 (Lemma R3Z (iii)), written ":iii<log3 sizes>" or ":iiifail" (zchain variant, 8 December 2026).
#   run: gap scripts/unit1a.g -c 'PORD := 2187; PID := 6576; NSAMPLE := 5; SEED := 5;' validation/c3gen/zwhy.g
SetPrintFormattingStatus( "*stdout*", false );
if not IsBound( NSAMPLE ) then NSAMPLE := 5; fi;
if not IsBound( SEED ) then SEED := 5; fi;
if not IsBound( TAG ) then TAG := ""; fi;
if not IsBound( OUTDIR ) then OUTDIR := FS39_Path( "validation/c3gen" ); fi;
OUT := Concatenation( OUTDIR, "/zwhy", TAG, "_", String( PORD ), "_", String( PID ), ".out" );
OUTS := OutputTextFile( OUT, true ); SetPrintFormattingStatus( OUTS, false );
Reset( GlobalMersenneTwister, SEED ); Reset( GlobalRandomSource, SEED );
Q := SmallGroup( PORD, PID );
n := Length( Factors( PORD ) ); s := 9 - n; d := RankPGroup( Q );
Qs := PqPCover( Q ); pc := Pcgs( Qs );
mg := pc{[ n + 1 .. Length( pc ) ]}; m := Length( mg );
N0 := PCentralSeries( Qs, 3 )[ PClassPGroup( Q ) + 1 ];
vec := g -> ExponentsOfPcElement( pc, g ){[ n + 1 .. Length( pc ) ]} * One( GF( 3 ) );
Nb := List( GeneratorsOfGroup( N0 ), vec );
AppendTo( OUTS, "# parent ", PORD, "#", PID, ", seed ", SEED, "\n" );
NamedChars := function( E )
    local ZE, PhiE, DE, O1Z, l, names, i, j, x, res, rn;
    ZE := Centre( E ); PhiE := FrattiniSubgroup( E ); DE := DerivedSubgroup( E ); O1Z := Omega( ZE, 3, 1 );
    l := [ ZE, PhiE, DE, O1Z, Agemo( ZE, 3 ), UpperCentralSeries( E )[ Maximum( 1, Length( UpperCentralSeries( E ) ) - 2 ) ],
           Agemo( E, 3 ), Omega( E, 3, 1 ), Centralizer( E, PhiE ), Centralizer( E, DE ), CommutatorSubgroup( DE, E ),
           CommutatorSubgroup( PhiE, E ), Agemo( PhiE, 3 ) ];
    names := [ "Z", "F", "D", "O1Z", "Z3", "Z2", "E3", "O1", "CF", "CD", "D2", "FE", "F3" ];
    res := []; rn := [];
    for i in [ 1 .. Length( l ) ] do
        if not ForAny( res, y -> y = l[i] ) then Add( res, l[i] ); Add( rn, names[i] ); fi;
    od;
    for i in [ 1 .. Length( res ) ] do for j in [ i + 1 .. Length( res ) ] do
        x := Intersection( res[i], res[j] );
        if not ForAny( res, y -> y = x ) then Add( res, x ); Add( rn, Concatenation( rn[i], "^", rn[j] ) ); fi;
    od; od;
    return [ res, rn ];
end;
Chain3 := function( E )
    local O, cl, L, i, j, x, reach, Y, X, ok, prev, k, ch;
    O := Omega( Centre( E ), 3, 1 );
    cl := NamedChars( E );
    L := [ TrivialSubgroup( E ), O ];
    for x in Concatenation( cl[1], [ Centre( FrattiniSubgroup( E ) ), CommutatorSubgroup( UpperCentralSeries( E )[ Maximum( 1, Length( UpperCentralSeries( E ) ) - 2 ) ], E ) ] ) do
        x := Intersection( x, O );
        if not ForAny( L, y -> y = x ) then Add( L, x ); fi;
    od;
    k := Length( L );
    for i in [ 1 .. k ] do for j in [ i + 1 .. k ] do
        x := ClosureGroup( L[i], L[j] );
        if not ForAny( L, y -> y = x ) then Add( L, x ); fi;
        x := Intersection( L[i], L[j] );
        if not ForAny( L, y -> y = x ) then Add( L, x ); fi;
    od; od;
    SortBy( L, Size );
    reach := List( L, x -> false ); prev := List( L, x -> 0 ); reach[1] := true;
    for i in [ 2 .. Length( L ) ] do
        for j in [ 1 .. i - 1 ] do
            if reach[j] and Size( L[j] ) < Size( L[i] ) and IsSubset( L[i], L[j] ) and Size( L[i] ) / Size( L[j] ) <= 27 then
                reach[i] := true; prev[i] := j; break;
            fi;
        od;
    od;
    i := PositionProperty( L, y -> y = O );
    if not reach[i] then return "iiifail"; fi;
    ch := [];
    while i > 1 do Add( ch, String( LogInt( Size( L[i] ), 3 ) ) ); i := prev[i]; od;
    return Concatenation( "iii", JoinStringsWithSeparator( Reversed( ch ), "." ) );
end;
MovChain := function( E, NE, Zs )
    local cl, X, Y, C, i, ch;
    cl := NamedChars( E );
    X := TrivialSubgroup( E ); ch := [];
    repeat
        Y := X;
        for i in [ 1 .. Length( cl[1] ) ] do
            C := cl[1][i];
            if IsSubset( Y, C ) then continue; fi;
            if IsSubset( X, CommutatorSubgroup( C, NE ) ) then Y := ClosureGroup( Y, C ); Add( ch, cl[2][i] ); fi;
        od;
        if Y = X then break; fi;
        X := Y; Add( ch, "|" );
    until IsSubset( X, Zs );
    if IsSubset( X, Zs ) then return JoinStringsWithSeparator( ch, "" ); fi;
    return fail;
end;
k := 0;
while k < NSAMPLE do
    U := RandomMat( m - s, m, GF( 3 ) );
    if RankMat( U ) <> m - s or RankMat( Concatenation( U, Nb ) ) <> m then continue; fi;
    k := k + 1;
    Ug := Subgroup( Qs, List( U, v -> Product( [ 1 .. m ], i -> mg[i]^IntFFE( v[i] ) ) ) );
    S := PcGroupCode( CodePcGroup( Image( NaturalHomomorphismByNormalSubgroup( Qs, Ug ) ) ), 3^9 );
    Zs := PCentralSeries( S, 3 )[ 3 ];
    seenkeys := []; pcgsS := Pcgs( S ); out := [];
    for Ec in FS38_Candidates( S ) do
        if Size( Ec ) <= 3 or IsCyclic( Ec ) then continue; fi;
        elab := IsElementaryAbelian( Ec );
        NE := Normalizer( S, Ec ); if NE = Ec then continue; fi;
        idx := Index( NE, Ec );
        if idx > 3 and Size( Ec ) < idx^2 then continue; fi;
        if idx = 3 then type := "C3"; elif idx = 9 then
            if ForAny( GeneratorsOfGroup( NE ), g -> not g^3 in Ec ) then type := "C9"; else type := "3^2"; fi;
        else type := FS38_SylowType( Image( NaturalHomomorphismByNormalSubgroup( NE, Ec ) ) ); fi;
        if type = fail then continue; fi;
        PhiE := FrattiniSubgroup( Ec );
        if Index( Ec, PhiE ) < idx^2 then continue; fi;
        if elab and not IsSubset( Ec, Centralizer( S, Ec ) ) then continue; fi;
        if not elab and not FS38_FaithfulOnFrattiniQuotient( NE, Ec, PhiE ) then continue; fi;
        key := FS38_SubgroupKey( pcgsS, Ec );
        if key in seenkeys then continue; fi;
        for g in RightTransversal( S, NE ) do AddSet( seenkeys, FS38_SubgroupKey( pcgsS, ConjugateSubgroup( Ec, g ) ) ); od;
        cl := NamedChars( Ec );
        why := cl[2]{ Filtered( [ 1 .. Length( cl[1] ) ], i -> cl[1][i] = Zs ) };
        if why = [] and NE = S then mc := MovChain( Ec, NE, Zs ); if mc <> fail then why := [ Concatenation( "Mov:", mc ) ]; fi; fi;
        if why = [] then why := [ "-", Chain3( Ec ) ]; fi;
        Add( out, Concatenation( "o", String( LogInt( Size( Ec ), 3 ) ), "i", String( idx ), "n", String( NE = S ), type, ":",
             JoinStringsWithSeparator( why, "/" ), ":w", String( LogInt( Size( Omega( Centre( Ec ), 3, 1 ) ), 3 ) ) ) );
    od;
    AppendTo( OUTS, k, ";", JoinStringsWithSeparator( out, "," ), "\n" );
od;
AppendTo( OUTS, "# done\n" );
QUIT;
