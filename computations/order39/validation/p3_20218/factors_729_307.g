# factors_729_307.g (14 December 2026): the saturated fusion systems F with O_3(F) = 1 and O^3(F) = F on
# SmallGroup(729,307), the factor of order 3^6 of p3.20218 = SmallGroup(729,307) x 3^{1+2}_+
# (validation/p3_20218/explore.out), found by AllFusionSystems, with Gamma_3'(F) as in ident_products.g
# (FSP_FactorData); some invariants of SmallGroup(729,307).  The four systems on 3^{1+2}_+ (Ruiz-Viruel) are in
# validation/p3_20223/factors_729_321.out.
#   run (in order39): gap -q -b -o 3g validation/p3_20218/factors_729_307.g > validation/p3_20218/factors_729_307.out
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order39/validation/r4c4_products/ident_products.g" ) );
Q := SmallGroup( 729, 307 );
Print( "#I 729#307: |Z| = ", Size( Centre( Q ) ), ", class ", NilpotencyClassOfGroup( Q ), ", exponent ", Exponent( Q ),
       ", d = ", Length( MinimalGeneratingSet( Q ) ), ", |Q'| = ", Size( DerivedSubgroup( Q ) ), ", abelian invariants ",
       AbelianInvariants( Q ), ", |Aut(Q)| = ", Size( AutomorphismGroup( Q ) ), "\n" );
t := Runtime();
sys := AllFusionSystems( Q );
Print( "#F [ 729, 307 ]: ", Length( sys ), " systems (", Runtime() - t, " ms)\n" );
for i in [ 1 .. Length( sys ) ] do
    d := FSP_FactorData( sys[i], Q );
    Print( "#F   [ 729, 307 ] #", i, ": ", FS38_DescLine( FS38_Describe( sys[i] ) ), "; |Gamma_3'| = ", d.gamma,
           ", Gamma_3' = ", StructureDescription( Image( d.hom ) ), "\n" );
    Print( "#E   [ 729, 307 ] #", i, " essential subgroups: ", List( sys[i]!.ess, E -> [ IdGroup( E ), StructureDescription( E ) ] ), "\n" );
od;
Print( "#DONE\n" );
QUIT;
