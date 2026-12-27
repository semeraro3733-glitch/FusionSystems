# Diagnostics for the tier-1 residue (8 December 2026): for the U of a sample file (cand9<TAG>_<o>_<p>.smp), list the
# candidates left by Tier1 with the CandCheck verdict and the characteristic chain used for the stability test (Kst).
#   run: gap scripts/unit1a.g -c 'PORD := 2187; PID := 6577; SMP := "cand9d_2187_6577.smp";' validation/c3gen/cand9diag.g
NSAMPLE := 0; WRITEDATA := false; NOQUIT := true; if IsBound( DTAG ) then TAG := DTAG; else TAG := "diag"; fi;
Read( FS39_Path( "validation/c3gen/cand9.g" ) );
ChainNames := function( Ec, NE )
    local cl, L, bc, ie, ch, nm, X, i, t, res, hj, triv;
    cl := NamedChars( Ec ); L := CharLattice( Ec, cl ); bc := BestChains( L );
    ie := PositionProperty( L, y -> y = Ec ); ch := ChainOf( L, bc, ie );
    t := First( GeneratorsOfGroup( NE ), g -> not g in Ec );
    res := [];
    for i in [ 1 .. Length( ch ) ] do
        X := ch[i];
        nm := PositionProperty( cl[1], y -> y = X );
        if nm <> fail then nm := cl[2][nm]; elif Size( X ) = 1 then nm := "1"; elif X = Ec then nm := "E"; else nm := "L"; fi;
        triv := "";
        if i > 1 then
            hj := NaturalHomomorphismByNormalSubgroupNC( NE, ch[i-1] );
            if ForAll( GeneratorsOfGroup( X ), g -> IsOne( Comm( Image( hj, g ), Image( hj, t ) ) ) ) then triv := "+"; else triv := "-"; fi;
        fi;
        Add( res, Concatenation( nm, String( LogInt( Size( X ), 3 ) ), triv ) );
    od;
    return JoinStringsWithSeparator( res, "<" );
end;
VNAMES := [ "F", "D", "E3", "D2", "FE", "F3", "P2", "P3" ];
# is there a chain 1 = X_0 < X_1 < ... < X_k = Ec of members of L with [X_i, t] <= X_{i-1}?  (then t lies in the
# stability group of a characteristic series of Ec, so Ec is not essential)
KSTPATH := "";
KstReach := function( L, Ec, NE, t, arg... )
    local reach, i, j, T, nm, prev, perm, path;
    if Length( arg ) > 0 then nm := arg[1]; else nm := List( L, x -> "?" ); fi;
    perm := Sortex( List( L, Size ) ); L := Permuted( L, perm ); nm := Permuted( nm, perm );
    T := SubgroupNC( NE, [ t ] );
    if Size( L[1] ) <> 1 or L[ Length( L ) ] <> Ec then Error( "KstReach" ); fi;
    reach := List( L, x -> false ); reach[1] := true; prev := List( L, x -> 0 );
    for i in [ 2 .. Length( L ) ] do
        for j in [ 1 .. i - 1 ] do
            if reach[j] and Size( L[j] ) < Size( L[i] ) and IsSubset( L[i], L[j] ) and IsSubset( L[j], CommutatorSubgroup( L[i], T ) ) then
                reach[i] := true; prev[i] := j; break;
            fi;
        od;
    od;
    if reach[ Length( L ) ] then
        path := []; i := Length( L );
        while i > 1 do Add( path, Concatenation( nm[i], String( LogInt( Size( L[i] ), 3 ) ) ) ); i := prev[i]; od;
        KSTPATH := JoinStringsWithSeparator( Reversed( path ), "<" );
    fi;
    return reach[ Length( L ) ];
end;
AddNew := function( L, X ) if not ForAny( L, Y -> Y = X ) then Add( L, X ); fi; end;
T1NAMES := [];
Tier1Lattice := function( Ec, prods )
    local base, L, k, i, j, ZE, nm, X, add;
    ZE := Centre( Ec );
    L := []; nm := [];
    add := function( X, s ) if not ForAny( L, Y -> Y = X ) then Add( L, X ); Add( nm, s ); fi; end;
    add( TrivialSubgroup( Ec ), "1" ); add( Ec, "E" ); add( ZE, "Z" ); add( Omega( ZE, 3, 1 ), "O1Z" );
    for i in VNAMES do add( VerbalSub( i, Ec ), i ); od;
    k := Length( L );
    for i in [ 1 .. k ] do for j in [ i + 1 .. k ] do
        add( Intersection( L[i], L[j] ), Concatenation( nm[i], "^", nm[j] ) );
        if prods then add( ClosureGroup( L[i], L[j] ), Concatenation( nm[i], "*", nm[j] ) ); fi;
    od; od;
    T1NAMES := nm;
    return L;
end;
KstTests := function( Ec, NE )
    local t, res, PhiE, L;
    t := First( GeneratorsOfGroup( NE ), g -> not g in Ec );
    PhiE := FrattiniSubgroup( Ec );
    res := [];
    if IsSubset( PhiE, CommutatorSubgroup( Ec, SubgroupNC( NE, [ t ] ) ) ) then Add( res, "Phi" ); fi;
    if KstReach( CharLattice( Ec, NamedChars( Ec ) ), Ec, NE, t ) then Add( res, "full" ); fi;
    L := Tier1Lattice( Ec, false );
    if KstReach( L, Ec, NE, t, T1NAMES ) then Add( res, Concatenation( "t1i[", KSTPATH, "]" ) ); fi;
    L := Tier1Lattice( Ec, true );
    if KstReach( L, Ec, NE, t, T1NAMES ) then Add( res, Concatenation( "t1ip[", KSTPATH, "]" ) ); fi;
    return JoinStringsWithSeparator( res, "," );
end;
f := InputTextFile( FS39_Path( Concatenation( "validation/c3gen/", SMP ) ) );
txt := ReadAll( f ); CloseStream( f );
txt := ReplacedString( txt, "\\\n", "" );
toks := SplitString( txt, " \n", " \n" );
pos := 1;
while pos <= Length( toks ) do
    if toks[pos] <> "S" then pos := pos + 1; continue; fi;
    k := Int( toks[pos+1] ); ord3p := Int( Filtered( toks[pos+2], IsDigitChar ) ); aut3 := ord3p = 1; pd := toks[pos+3]; nt := Int( toks[pos+4] );
    pos := pos + 5 + nt;
    P := List( [ 1 .. m ], i -> [ Int( [ pd[2*i-1] ] ), Int( [ pd[2*i] ] ) ] * one );
    Ub := TriangulizedMat( NullspaceMat( P ) );
    Ug := SubgroupNC( Qs, List( Ub, eltM ) );
    natU := NaturalHomomorphismByNormalSubgroupNC( Qs, Ug ); S := Image( natU );
    Zs := Image( natU, Mg );
    ASAMP := fail; AUTN := [];
    clist := List( [ 1 .. Length( CU ) ], i -> [ CU[i], "u", i - 1 ] );
    low := LowerOf( P );
    Append( clist, List( low, e -> [ CL[ e[1] ], e[2], Length( CU ) + e[1] - 1 ] ) );
    seen := [];
    for c in clist do
        R := c[1];
        if c[3] in seen then continue; fi;
        t1 := Tier1( R, P, ord3p, fail );
        if t1[1] <> "res" then continue; fi;
        Add( seen, c[3] );
        Ec := Image( natU, PreImage( natM, R.Eb ) );
        NE := Normalizer( S, Ec );
        r3 := CandCheck( S, Ec, NE, Zs );
        Say( "S", k, " cand ", c[3], " ", c[2], " |E|=3^", LogInt( Size( Ec ), 3 ), " idx ", Index( NE, Ec ), " |S:NE| ", Index( S, NE ),
             " t1 ", t1[2], " r3 ", r3, " chain ", ChainNames( Ec, NE ), " kst ", KstTests( Ec, NE ),
             " inv Z", LogInt( Size( Centre( Ec ) ), 3 ), " F", LogInt( Size( FrattiniSubgroup( Ec ) ), 3 ),
             " O1Z", LogInt( Size( Omega( Centre( Ec ), 3, 1 ) ), 3 ), " ab ", IsAbelian( Ec ), " exp ", Exponent( Ec ) );
    od;
od;
Say( "# done" );
QUIT;
