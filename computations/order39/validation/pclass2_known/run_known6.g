# Identification of the systems of known.6 (3-class 2) as products and diagonal systems of systems on its direct
# factors (validation/pclass2_known/ident_general.g), with the systems on the factor S2 from the Stage 2 machinery of
# order38 (30 November 2026)
#
# S = S1 x S2 with S1 = 3^{1+2}_+ (E_1 = PSL_3(3), E_2 = 2F4(2)', E_3 = Aut(PSL_3(3)), E_4 = 2F4(2)) and S2 = S1 x S1.
# A factor of type 1 (E_1 or E_3) has 2 S-classes of essential subgroups, one of type 2 (E_2 or E_4) has 4.  So the
# total number of S2-classes of essential subgroups of a system on S2 is 4, 6 or 8 when its two factors are of the
# types {1,1}, {1,2} or {2,2}.  The systems on S2 of the types {1,1} and {2,2} come first (FSP_SYS2_PASSES): up to an
# automorphism of S permuting the factors, every system on S is a product or a diagonal system with S1 the factor of
# the odd type, or the factor fixed by the transposition (if any) of Out_F(S); so the first pass should match every
# stored system, and the second (S2 of type {1,2}) gives only duplicates.
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SizeScreen( [ 4096, 24 ] );
Read( FS_Repo( "order39/validation/pclass2_known/ident_general.g" ) );
FSP_STAGE2_FOR_S2 := true;
# the finer matching keys (module of Out_F(S) on S/Phi(S), F-class sizes of elements), from 1 December 2026, 05:35 UTC
FSP_FINE_KEYS := true;
FSP_STAGE2_LOG := FS_Repo( "order39/validation/pclass2_known/run_known6_stage2_S2.log" );
# the total number of S-classes of essential subgroups in a description line (the numbers before " S-class(es)")
FSP_SClassTotal := function( line )
    local n, pos, k, j;
    n := 0; pos := 1;
    while true do
        k := PositionSublist( line, " S-class(es)", pos );
        if k = fail then break; fi;
        j := k - 1;
        while j >= 1 and line[j] in "0123456789" do j := j - 1; od;
        n := n + Int( line{ [ j + 1 .. k - 1 ] } );
        pos := k + 1;
    od;
    return n;
end;
FSP_SYS2_PASSES := function( sys2 )
    local tot;
    tot := List( sys2, G -> FSP_SClassTotal( FS38_DescLine( FS38_Describe( G ) ) ) );
    Print( "  S-classes of essential subgroups of the systems on S2: ", tot, "\n" );
    return [ Filtered( [ 1 .. Length( sys2 ) ], j -> tot[j] <> 6 ), Filtered( [ 1 .. Length( sys2 ) ], j -> tot[j] = 6 ) ];
end;
# resume after the container restart of 1 December 2026, 02:17 UTC (31 products of the first run, run_known6_try1.out)
if IsExistingFile( FS_Repo( "order39/validation/pclass2_known/resume_known6.g" ) ) then
    Read( FS_Repo( "order39/validation/pclass2_known/resume_known6.g" ) );
fi;
t0 := Runtime();
res := FSP_IdentifyGeneral( "known.6", 13649870709307318731008, [ 27, 3 ] );
Print( "result: ", res, " (", Runtime() - t0, " ms)\n" );
QUIT;
