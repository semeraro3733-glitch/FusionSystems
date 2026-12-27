# Check of the refinement of test I.2-4 (notes.md, section "Z-movers", case B2(c) with rk = 1, 9 December 2026).
# Claim: if h in U = <b, c> has rank N_h = 1 and sigma(h, .) = 0 (i.e. [z1, h] = [z2, h] = 1), then for every
# lam, mu in GF(3) the subgroup E = <h y^lam, h' y^mu, Phi(S)> (h' the complement of h used by the filter) has order
# 3^7, N_S(E) = S, Out_S(E) = 3^2, and the Jordan types on E/Phi(E) of the four subgroups of order 3 of Out_S(E) are
# not "all equal or equal in two pairs", so FS39_Pattern32Candidates( S, E ) = [] (pattern32.g: E is not essential).
# Part A: random parameter sets (RandomP425 of param425.g).  Part B: the 40 groups of sample_lines.txt (groups of
# q425 whose mask drops from 64 to 0 with the refinement).  Part C: Stage 1a and the prefilter of Stage 1b on the
# first 12 of them.
# Run with:
#   gap -q -b -o 3g -l ";<repo>/gap" scripts/stage1b2_batch.g validation/r4c3_425/i24/check.g -c 'I24RunAll(); QUIT;'
Read( FS39_Path( "validation/r4c3_425/param425.g" ) );
I24_LINES := [ [ 1, 0 ], [ 0, 1 ], [ 1, 1 ], [ 1, 2 ] ];
I24_COMP := [ [ 0, 1 ], [ 1, 0 ], [ 0, 1 ], [ 0, 1 ] ];

# true if some element of N \ E acts trivially on E/Phi(E)
I24TrivialOnFrattini := function( S, E, N )
    local pcM, mats, T;
    pcM := InducedPcgs( Pcgs( S ), E ) mod InducedPcgs( Pcgs( S ), FrattiniSubgroup( E ) );
    mats := List( GeneratorsOfGroup( N ), s -> List( pcM, e -> ExponentsOfPcElement( pcM, e^s ) ) * One( GF( 3 ) ) );
    T := Group( mats, IdentityMat( Length( pcM ), GF( 3 ) ) );
    return Size( T ) < Size( N ) / Size( E );
end;

# the h of the claim, and for each the subgroups E (Phi(E) <> Z) with their test results
I24Check := function( P )
    local S, g, b, c, y, z1, z2, zexp, Phi, out, ih, h, hp, Nh, lam, mu, E, N, pat;
    S := MakeS425( P );
    g := Pcgs( S );
    b := g[2]; c := g[3]; y := g[4]; z1 := g[5]; z2 := g[6];
    zexp := x -> ExponentsOfPcElement( g, x ){[ 7 .. 9 ]} * One( GF( 3 ) );
    Phi := FrattiniSubgroup( S );
    if Size( Phi ) <> 3^5 or Size( Centre( S ) ) < 27 then return fail; fi;
    out := [];
    for ih in [ 1 .. 4 ] do
        h := b^I24_LINES[ih][1] * c^I24_LINES[ih][2];
        hp := b^I24_COMP[ih][1] * c^I24_COMP[ih][2];
        Nh := List( [ y, z1, z2 ], r -> zexp( Comm( r, h ) ) );
        if RankMat( Nh ) <> 1 or not IsZero( Nh[2] ) or not IsZero( Nh[3] ) then continue; fi;
        for lam in [ 0 .. 2 ] do
            for mu in [ 0 .. 2 ] do
                E := Subgroup( S, Concatenation( [ h * y^lam, hp * y^mu ], GeneratorsOfGroup( Phi ) ) );
                # the filter considers only Phi(E) <> Z (if Phi(E) = Z, Z is characteristic in E: no Z-mover)
                if Size( FrattiniSubgroup( E ) ) = 27 then continue; fi;
                N := Normalizer( S, E );
                pat := FS39_Pattern32Candidates( S, E );
                # pat = []: pattern32 excludes E; otherwise E is still excluded if some element of N_S(E) \ E acts
                # trivially on E/Phi(E) (then Out_S(E) meets the 3-group kernel of Out(E) -> Aut(E/Phi(E)))
                Add( out, [ ih, lam, mu, Size( E ) = 3^7, Size( N ) = 3^9, pat = [] or I24TrivialOnFrattini( S, E, N ) ] );
            od;
        od;
    od;
    return out;
end;

I24Summary := function( res )
    local all;
    all := Concatenation( res );
    return [ Length( all ), Number( all, r -> r[4] and r[5] and r[6] ), Filtered( all, r -> not ( r[4] and r[5] and r[6] ) ) ];
end;

I24RunAll := function()
    local res, n, P, r, lines, l, w, d, cnt, S, code, t, ch, pre, i;
    # Part A
    Reset( GlobalMersenneTwister, 1 );
    res := []; n := 0;
    while n < 400 do
        P := RandomP425();
        r := I24Check( P );
        if r = fail then continue; fi;
        n := n + 1;
        if Length( r ) > 0 then Add( res, r ); fi;
    od;
    Print( "A: 400 random parameter sets, ", Length( res ), " with an h of the claim; [subgroups E, E as claimed, failures] = ",
           I24Summary( res ), "\n" );
    # Part B
    lines := Filtered( SplitString( StringFile( FS39_Path( "validation/r4c3_425/i24/sample_lines.txt" ) ), "\n" ), l -> l <> "" );
    res := []; cnt := 0;
    for l in lines do
        w := SplitString( l, " " );
        d := List( w[2], c -> IntChar( c ) - 48 );
        P := List( [ 0 .. 12 ], i -> d{[ 3 * i + 1 .. 3 * i + 3 ]} );
        r := I24Check( P );
        if r = fail or Length( r ) = 0 then Print( "B: group ", w[1], ": no h of the claim (unexpected)\n" ); continue; fi;
        cnt := cnt + 1;
        Add( res, r );
    od;
    Print( "B: ", Length( lines ), " groups of q425 with mask 64 -> 0, ", cnt, " with an h of the claim; [subgroups E, as claimed, failures] = ",
           I24Summary( res ), "\n" );
    # Part C
    for i in [ 1 .. 12 ] do
        w := SplitString( lines[i], " " );
        d := List( w[2], c -> IntChar( c ) - 48 );
        P := List( [ 0 .. 12 ], i -> d{[ 3 * i + 1 .. 3 * i + 3 ]} );
        code := CodePcGroup( MakeS425( P ) );
        S := PcGroupCode( code, 3^9 );
        t := Runtime();
        ch := FS38_Cheap( S );
        if ch.status = "survive" then
            pre := FS39_PreFilter1b( S );
            if pre = fail then pre := "kept by the prefilter"; else pre := Concatenation( "prefilter: ", pre ); fi;
        else
            pre := "";
        fi;
        Print( "C: group ", w[1], ": Stage 1a ", ch.status, ", candidates ", List( ch.cands, x -> [ x.order, Size( Normalizer( S, x.E ) ) / x.order ] ),
               " ", pre, " (", Runtime() - t, " ms)\n" );
    od;
end;

# Part A2 (independent of the filter): random parameter sets with s_bb = s_bc = 0, so that h = b has sigma(b, .) = 0,
# and gam_b <> 0 (then rank N_b = 1); tau_b, tau_c, s_cc must span GF(3)^3
I24RunA2 := function( n )
    local res, k, P, r;
    Reset( GlobalMersenneTwister, 2 );
    res := []; k := 0;
    while k < n do
        P := RandomP425();
        P[3] := [ 0, 0, 0 ]; P[4] := [ 0, 0, 0 ];
        if RankMat( P{[ 1, 2, 5 ]} * One( GF( 3 ) ) ) < 3 or IsZero( P[8] ) then continue; fi;
        r := I24Check( P );
        if r = fail then continue; fi;
        k := k + 1;
        if Length( r ) > 0 then Add( res, r ); fi;
    od;
    Print( "A2: ", n, " random parameter sets with sigma(b, .) = 0 and gam_b <> 0, ", Length( res ),
           " with a subgroup E (Phi(E) <> Z); [subgroups E, as claimed, failures] = ", I24Summary( res ), "\n" );
end;

# Part C2: Stage 1a and the prefilter of Stage 1b on the groups of a file of unit lines (consistency: every group of
# mask 64 -> 0 must be rejected by Stage 1a or by the prefilter, or else go on to Stage 2 with 0 systems)
I24RunC := function( file )
    local lines, l, w, d, P, code, S, t, ch, pre, kept, rej1a, rejpre;
    lines := Filtered( SplitString( StringFile( file ), "\n" ), l -> l <> "" );
    kept := []; rej1a := 0; rejpre := 0;
    for l in lines do
        w := SplitString( l, " " );
        d := List( w[2], c -> IntChar( c ) - 48 );
        P := List( [ 0 .. 12 ], i -> d{[ 3 * i + 1 .. 3 * i + 3 ]} );
        code := CodePcGroup( MakeS425( P ) );
        S := PcGroupCode( code, 3^9 );
        t := Runtime();
        ch := FS38_Cheap( S );
        if ch.status <> "survive" then rej1a := rej1a + 1; continue; fi;
        pre := FS39_PreFilter1b( S );
        if pre = fail then Add( kept, [ Int( w[1] ), code ] ); else rejpre := rejpre + 1; fi;
    od;
    Print( "C2: ", Length( lines ), " groups: ", rej1a, " rejected by Stage 1a, ", rejpre, " by the prefilter of Stage 1b, ",
           Length( kept ), " kept: ", List( kept, x -> x[1] ), "\n" );
    return kept;
end;
