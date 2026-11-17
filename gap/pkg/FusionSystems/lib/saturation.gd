#############################################################################
##
##  saturation.gd          FusionSystems package
##
##  The saturation test, O_p(F) and the focal subgroup.
##
DeclareProperty( "IsSaturated", IsFusionSystem );
DeclareOperation( "IsReceptive", [ IsFusionSystem, IsGroup ] );
DeclareOperation( "HasSurjectivityProperty", [ IsFusionSystem, IsGroup ] );
DeclareAttribute( "OpF", IsFusionSystem );
DeclareAttribute( "FocalSubgroup", IsFusionSystem );
DeclareProperty( "IsOpFTrivial", IsFusionSystem );
DeclareProperty( "IsPPerfectFusionSystem", IsFusionSystem );
DeclareGlobalFunction( "FS_CentricClassesInEssentials" );
## the S-classes (numbers in the registry of S) of the S-centric subgroups of a subgroup E of S
DeclareAttribute( "FSCentricClassIds", IsGroup, "mutable" );
DeclareGlobalFunction( "FS_CentricClassIdsIn" );
DeclareGlobalFunction( "FS_SaturationTest" );
DeclareGlobalFunction( "FS_IsSaturatedWithReason" );
DeclareGlobalFunction( "FS_SaturationCheckClasses" );
DeclareGlobalFunction( "FS_CommutatorWithAutomorphisms" );
## the modulo pcgs of P mod Phi(P) (kept in P) and the matrix of a map on P/Phi(P)
DeclareAttribute( "FSFrattiniPcgs", IsGroup, "mutable" );
DeclareGlobalFunction( "FS_FrattiniMatrix" );
DeclareGlobalFunction( "FS_FrattiniImage" );
DeclareGlobalFunction( "FS_PCoreOrderOfAutomizer" );
