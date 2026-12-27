# S = fibre product of S/T_1 and S/T_2 over C_3 = S/(T_1 T_2), for the five groups.  Decide whether S = { (g,h) in That x That : gT = hT }
# and / or gT = (hT)^-1, from an isomorphism phi: S/T_1 -> S/T_2 with phi(T_1T_2/T_1) = T_1T_2/T_2 and from N_Aut(That)(T).
SizeScreen( [ 4096, 24 ] ); SetPrintFormattingStatus( "*stdout*", false );
Read( "<scratch>/fam2/codes5.g" );
JOBS := JOBS{ [ 1, 2, 3 ] };
for j in JOBS do
    S := PcGroupCode( j[2], 3^9 );
    ns := Filtered( NormalSubgroups( S ), N -> Size( N ) = 81 );
    prs := Filtered( Combinations( [ 1 .. Length( ns ) ], 2 ), c -> Size( Intersection( ns[c[1]], ns[c[2]] ) ) = 1 and IdGroup( ns[c[1]] )[2] = j[4] and IdGroup( ns[c[2]] )[2] = j[4] );
    Print( "#F ", j[1], " normal subgroups of order 81: ", Length( ns ), ", pairs ", Length( prs ), "\n" );
    res := [];
    for c in prs do
        T1 := ns[c[1]]; T2 := ns[c[2]]; Q := ClosureGroup( T1, T2 );
        p1 := NaturalHomomorphismByNormalSubgroup( S, T1 ); p2 := NaturalHomomorphismByNormalSubgroup( S, T2 );
        H1 := Image( p1 ); H2 := Image( p2 ); K1 := Image( p1, Q ); K2 := Image( p2, Q );
        phi := IsomorphismGroups( H1, H2 );
        # adjust phi by an automorphism of H2 such that K1 -> K2
        au := AutomorphismGroup( H2 );
        im := Image( phi, K1 );
        orb := [ im ]; reps := [ IdentityMapping( H2 ) ]; pos := 0; hit := fail;
        if im = K2 then hit := IdentityMapping( H2 ); fi;
        while hit = fail and pos < Length( orb ) do
            pos := pos + 1;
            for a in GeneratorsOfGroup( au ) do
                y := Image( a, orb[pos] );
                if not y in orb then Add( orb, y ); Add( reps, reps[pos] * a ); if y = K2 then hit := reps[Length( reps )]; break; fi; fi;
            od;
        od;
        if hit = fail then Add( res, "no iso" ); continue; fi;
        phi := phi * hit;
        x := First( GeneratorsOfGroup( S ), g -> not g in Q );
        # phi( x T_1 ) = x^e T_2 mod K2
        e := First( [ 1, -1 ], e -> Image( phi, Image( p1, x ) ) * Image( p2, x )^-e in K2 );
        # does N_Aut(H2)(K2) contain an element inverting H2/K2?
        st := Stabilizer( au, K2, function( U, a ) return Image( a, U ); end );
        y := Image( p2, x );
        inv := ForAny( GeneratorsOfGroup( st ), a -> Image( a, y ) * y in K2 );
        Add( res, [ e, inv, IdGroup( H1 )[2], IdGroup( K1 )[2], IsCharacteristicSubgroup( H2, K2 ) ] );
    od;
    Print( "#F ", j[1], " [ e, some automorphism of That inverts That/T, That = 243#, T = 81#, T char ]: ", Collected( res ), "\n" );
od;
Print( "#DONE\n" ); QUIT;
