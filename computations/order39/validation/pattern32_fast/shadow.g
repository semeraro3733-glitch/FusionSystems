# Shadow check of FS39_Pattern32Candidates of scripts/pattern32.g (version of 9 December 2026: optional arguments
# N = N_S(P) and FP = Phi(P), and the image T of N_S(P) from two matrices instead of Size( T ) and
# MinimalGeneratingSet( T ) of the matrix group).  Read after the new scripts/pattern32.g, before a Stage 1a run.
# Every call of FS39_Pattern32Candidates in the run (Stage 1a with N and Phi from pass 1, the prefilter of Stage 1b
# without them) goes through the wrapper below, which returns the result of the new function on the arguments of the
# call and compares it with the function before 9 December 2026 (FS39_Pattern32CandidatesOld, the code of the
# earlier file) and with the new function without the optional arguments, each on a new subgroup object with the
# generators of P.  Output SH_OUT: a line for each difference, and the totals (every 200 calls and at the end of the drivers).
if not IsBound( SH_OUT ) then SH_OUT := "shadow_p32.txt"; fi;
FS39_Pattern32CandidatesOld := function( S, P )
    local N, inv, sections, pcM, mats, T;
    N := Normalizer( S, P );
    if Size( N ) / Size( P ) <> 9 or ForAny( GeneratorsOfGroup( N ), g -> not g^3 in P ) then return fail; fi;
    sections := [ [ "P/Phi(P)", InducedPcgs( Pcgs( S ), P ) mod InducedPcgs( Pcgs( S ), FrattiniSubgroup( P ) ) ] ];
    if IsAbelian( P ) then
        inv := AbelianInvariants( P );
        if Number( inv, x -> x = 9 ) = 1 and ForAll( inv, x -> x = 3 or x = 9 ) then
            Add( sections, [ "Omega_1(P)/Phi(P)", InducedPcgs( Pcgs( S ), Omega( P, 3 ) ) mod InducedPcgs( Pcgs( S ), FrattiniSubgroup( P ) ) ] );
        fi;
    fi;
    for pcM in sections do
        if Length( pcM[2] ) < 2 then continue; fi;
        mats := List( GeneratorsOfGroup( N ), s -> ImmutableMatrix( GF( 3 ),
                    List( pcM[2], e -> ExponentsOfPcElement( pcM[2], e^s ) ) * One( GF( 3 ) ) ) );
        T := Group( mats, IdentityMat( Length( pcM[2] ), GF( 3 ) ) );
        if Size( T ) <> 9 then continue; fi;
        if not FS39_Pattern32Allowed( T ) then
            return [];
        fi;
    od;
    return fail;
end;
SH_New := FS39_Pattern32Candidates;
if NumberArgumentsFunction( SH_New ) >= 0 then Error( "shadow.g: read the new scripts/pattern32.g first" ); fi;
SH := rec( calls := 0, withN := 0, fail := 0, excluded := 0, other := 0, diff := 0, tnew := 0, told := 0, tplain := 0 );
SH_Totals := function()
    AppendTo( SH_OUT, "# totals ", String( SH ), "\n" );
end;
FS39_Pattern32Candidates := function( S, P, rest... )
    local t, r1, r0, r2, lev;
    SH.calls := SH.calls + 1;
    if Length( rest ) > 0 then SH.withN := SH.withN + 1; fi;
    t := Runtime(); r1 := CallFuncList( SH_New, Concatenation( [ S, P ], rest ) ); SH.tnew := SH.tnew + Runtime() - t;
    lev := InfoLevel( InfoFusionSystems ); SetInfoLevel( InfoFusionSystems, 0 );
    t := Runtime(); r0 := FS39_Pattern32CandidatesOld( S, SubgroupNC( S, GeneratorsOfGroup( P ) ) ); SH.told := SH.told + Runtime() - t;
    t := Runtime(); r2 := SH_New( S, SubgroupNC( S, GeneratorsOfGroup( P ) ) ); SH.tplain := SH.tplain + Runtime() - t;
    SetInfoLevel( InfoFusionSystems, lev );
    if r1 = fail then SH.fail := SH.fail + 1; elif r1 = [] then SH.excluded := SH.excluded + 1; else SH.other := SH.other + 1; fi;
    if r1 <> r0 or r2 <> r0 then
        SH.diff := SH.diff + 1;
        AppendTo( SH_OUT, "DIFFERENT: code ", String( CodePcGroup( S ) ), " P ",
                  String( List( GeneratorsOfGroup( P ), g -> ExponentsOfPcElement( Pcgs( S ), g ) ) ),
                  " new ", String( r1 ), " old ", String( r0 ), " new without N, Phi ", String( r2 ), "\n" );
    fi;
    if SH.calls mod 200 = 0 then SH_Totals(); fi;
    return r1;
end;
# (the drivers ab9t_sh.g and q425_sh.g call SH_Totals at the end: InstallAtExit does not run at QUIT)
