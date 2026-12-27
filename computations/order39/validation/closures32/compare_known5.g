# closures32.g against pclass2_a2.g on known.5 = UT_3(3) x UT_3(9): for each class of proto-essential subgroups
# P = 3^{1+2}_+ x 3^4 (order 3^7, index 9), the closures O^{3'}(A) of the candidates A of pclass2_a2.g (the
# complete candidate list, which gave the 32 systems of known.5) must be the closures of closures32.g, up to
# N_{Out(P)}(Out_S(P))-conjugacy.
FS39_USE_CLOSURES32 := true;
S := PcGroupCode( 259877299921675496885916698948077056, 3^9 );
cheap := FS38_Cheap( S );
for c in cheap.cands do
    P := c.E;
    if c.elab or c.index < 9 or IsAbelian( P ) then continue; fi;
    h := FS_AutHandle( P ); outd := FS_OutData( P ); Mbar := outd.Mbar;
    T := FS_AutSubgroup( h, FS_AutomizerGenerators( S, P ) ); Tbar := Image( outd.q, T );
    W := Normalizer( Mbar, Tbar );
    t := Runtime();
    A := FS39_PClass2A2Candidates( S, P );
    Print( "#K |P| = ", Size( P ), ", |Z(P)| = ", Size( Center( P ) ), ": pclass2_a2.g gives ", Length( A ), " candidates (", Runtime() - t, " ms)\n" );
    A := List( A, H -> function() if IsGroup( H ) and IsSubset( h.model, H ) then return Image( outd.q, H ); fi;
                                    if IsGroup( H ) then H := GeneratorsOfGroup( H ); fi; return Image( outd.q, FS_AutSubgroup( h, H ) ); end() );
    A := Filtered( A, H -> FS_PPart( Size( H ), 3 ) = Size( Tbar ) and IsSubset( H, Tbar ) and HasStronglyPEmbeddedSubgroup( H, 3 ) );
    K1 := [];
    for H in A do
        K := NormalClosure( H, Tbar );
        if not ForAny( K1, L -> Size( L ) = Size( K ) and RepresentativeAction( W, L, K ) <> fail ) then Add( K1, K ); fi;
    od;
    t := Runtime();
    r := FS39_Closures32( S, P );
    K2 := List( r.closures, K -> Image( outd.q, K ) );
    Print( "#K   ", Length( A ), " candidates with a strongly 3-embedded subgroup, ", Length( K1 ), " closures O^{3'} of orders ", List( K1, Size ),
           "; closures32.g: ", Length( K2 ), " closures of orders ", List( K2, Size ), " (", Runtime() - t, " ms)\n" );
    same := Length( K1 ) = Length( K2 ) and ForAll( K1, K -> ForAny( K2, L -> Size( L ) = Size( K ) and RepresentativeAction( W, L, K ) <> fail ) );
    Print( "#K   same up to N(Out_S(P))-conjugacy: ", same, "\n" );
od;
QUIT;
