#############################################################################
##
##  tests5.g      Additions to Stage 1a (../order76/scripts/reduce.g) for
##                the groups of order 5^7.
##
##  (N1) Candidates E which are not elementary abelian, with T = Out_S(E)
##  of order 25.  For an essential subgroup E the group Out_F(E) acts
##  faithfully on V = E/Phi(E) (the kernel of Aut(E) -> GL(V) is a 5-group
##  and O_5(Out_F(E)) = 1), its image has the image of T as a Sylow
##  5-subgroup and has a strongly 5-embedded subgroup, and
##  |V| >= |T|^2 = 5^4.  In a group S of order 5^7 this forces |E| = 5^5,
##  dim V = 4 (and E normal in S).  By the Proposition of
##  noncyclic_tables.g the image of T in GL(V) is then conjugate to the
##  subgroup T of a row of the table of GL_4(5), and the image M of Aut(E)
##  in GL(V) contains a subgroup Y isomorphic to SL_2(25) or L_2(25) which
##  is irreducible on V; so |M| is divisible by |L_2(25)| = 7800 and M is
##  irreducible on V.  (It follows that E is extraspecial of exponent 5:
##  E' = Phi(E) has order 5, and the commutator form on V is invariant
##  under Y, hence non-degenerate, and Omega_1(E) Phi(E) is invariant.)
##
##  The test is applied after the tests of FS76_FullTest, for dim V = 4.
##
FS57_FullTest0 := FS76_FullTest;
FS57_N1Rejects := 0;
FS76_FullTest := function( S, E, pre )
    local c, pcgsQ, Tm, row, a, one, mats, M, F;
    c := FS57_FullTest0( S, E, pre );
    if c = fail or pre.elab or pre.type <> "5^2" or FS76_P <> 5 then return c; fi;
    F := FS76_F;
    pcgsQ := ModuloPcgs( E, pre.Phi );
    if Length( pcgsQ ) <> 4 then return c; fi;
    # the image of T in GL(E/Phi(E)) (T acts faithfully: FS76_PreTest)
    Tm := List( ModuloPcgs( pre.N, E ), n -> FS76_FrattiniMatrix( pcgsQ, g -> g^n ) );
    row := FS76_TableRow( 4, "5^2", Tm );
    if row = fail then return c; fi;                 # no table
    if row = false then FS57_N1Rejects := FS57_N1Rejects + 1; return fail; fi;
    # the image M of Aut(E) in GL(E/Phi(E))
    a := c.aut;
    one := IdentityMat( 4, F );
    mats := List( Concatenation( a.glAutos, a.agAutos ), aut -> FS76_FrattiniMatrix( pcgsQ, g -> ImagesRepresentative( aut, g ) ) );
    mats := Filtered( mats, m -> m <> one );
    if Length( mats ) = 0 then FS57_N1Rejects := FS57_N1Rejects + 1; return fail; fi;
    if not MTX.IsIrreducible( GModuleByMats( mats, F ) ) then FS57_N1Rejects := FS57_N1Rejects + 1; return fail; fi;
    M := Group( mats, one );
    if Size( M ) mod 7800 <> 0 then FS57_N1Rejects := FS57_N1Rejects + 1; return fail; fi;
    return c;
end;
