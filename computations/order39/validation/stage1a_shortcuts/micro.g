# (i) candidates normal in S: how many, and IsNormal against Normalizer (fresh copies of Ec)
# (ii) the type of N/Ec for |N:Ec| = 9 from the generators of N (g^3 in Ec) against FS38_SylowType of the quotient
out := FS39_PROF_OUT; PrintTo( out, "" );
for p in FS39_PROF_PICKS do
    x := GRPS39_CLASS_MATRIX[ p[2] ][ p[3] ][ p[4] ];
    desc := FS39_ParentDescendants( x );
    rng := [ p[5] .. Minimum( p[5] + p[6] - 1, Length( desc ) ) ];
    acc := rec( n := 0, normal := 0, t_isnormal := 0, t_normalizer := 0, t_normalizer_nonnormal := 0, idx9 := 0, t_type_nat := 0, t_type_gens := 0, type_differs := 0, idx_big := 0 );
    for i in rng do
        S := desc[i];
        if Index( S, Centre( S ) ) <= 9 then continue; fi;
        for Ec in FS38_Candidates( S ) do
            if Size( Ec ) <= 3 or IsCyclic( Ec ) then continue; fi;
            acc.n := acc.n + 1;
            E1 := Group( GeneratorsOfGroup( Ec ) );
            t := Runtime(); nm := IsNormal( S, E1 ); acc.t_isnormal := acc.t_isnormal + Runtime() - t;
            E2 := Group( GeneratorsOfGroup( Ec ) );
            t := Runtime(); N := Normalizer( S, E2 ); t := Runtime() - t; acc.t_normalizer := acc.t_normalizer + t;
            if nm then acc.normal := acc.normal + 1; if N <> S then Error( "normal but N <> S" ); fi;
            else acc.t_normalizer_nonnormal := acc.t_normalizer_nonnormal + t; fi;
            idx := Index( N, Ec );
            if idx = 9 then
                acc.idx9 := acc.idx9 + 1;
                t := Runtime(); ty1 := FS38_SylowType( Image( NaturalHomomorphismByNormalSubgroup( N, E2 ) ) ); acc.t_type_nat := acc.t_type_nat + Runtime() - t;
                t := Runtime(); if ForAny( GeneratorsOfGroup( N ), g -> not g^3 in E2 ) then ty2 := "C9"; else ty2 := "3^2"; fi; acc.t_type_gens := acc.t_type_gens + Runtime() - t;
                if ty1 <> ty2 then acc.type_differs := acc.type_differs + 1; fi;
            elif idx > 9 then acc.idx_big := acc.idx_big + 1;
            fi;
        od;
    od;
    AppendTo( out, "r", p[2], "c", p[3], " u", p[1], " parent ", p[4], " descendants ", rng[1], "-", rng[Length(rng)], ": ", acc, "\n" );
od;
QUIT;
