# factors_729_321.g (14 December 2026): the saturated fusion systems F with O_3(F) = 1 and O^3(F) = F on
# SmallGroup(729,321) = Syl_3(PSU_4(3)) = Syl_3(McL) found by AllFusionSystems, with Gamma_3'(F) as in
# ident_products.g (FSP_FactorData), for comparison with Table 2 of Baccanelli, Franchi and Mainardis, Fusion systems
# on a Sylow 3-subgroup of the McLaughlin group, J. Group Theory (2019), DOI 10.1515/jgth-2019-2045 (13 systems,
# all realizable: U_4(3), U_4(3).2_1, .2_2, .2_3, .2^2_122, .2^2_133, .4, Aut(U_4(3)), McL, Aut(McL), Co_2,
# L_6(q) and L_6(q)<phi> with q = 4, 7 mod 9).  And the four systems on 3^{1+2}_+ (Ruiz-Viruel).
#   run (in order39): gap -q -b -o 3g validation/p3_20223/factors_729_321.g > validation/p3_20223/factors_729_321.out
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order39/validation/r4c4_products/ident_products.g" ) );
for id in [ [ 729, 321 ], [ 27, 3 ] ] do
    Q := SmallGroup( id );
    t := Runtime();
    sys := AllFusionSystems( Q );
    Print( "#F ", id, ": ", Length( sys ), " systems (", Runtime() - t, " ms)\n" );
    for i in [ 1 .. Length( sys ) ] do
        d := FSP_FactorData( sys[i], Q );
        Print( "#F   ", id, " #", i, ": ", FS38_DescLine( FS38_Describe( sys[i] ) ), "; |Gamma_3'| = ", d.gamma,
               ", Gamma_3' = ", StructureDescription( Image( d.hom ) ), "\n" );
    od;
od;
Print( "#DONE\n" );
QUIT;
