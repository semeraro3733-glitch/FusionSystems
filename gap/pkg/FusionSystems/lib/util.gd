#############################################################################
##
##  util.gd                FusionSystems package
##
##  Low level helpers: restriction and transport of automorphisms,
##  automizers, conjugacy class bookkeeping and the cheap Parker-Semeraro
##  tests on p-groups.
##
DeclareInfoClass( "InfoFusionSystems" );

DeclareGlobalFunction( "FS_PPart" );
DeclareGlobalFunction( "FS_PcgsOf" );
DeclareGlobalFunction( "FS_HomByImages" );
DeclareGlobalFunction( "FS_IdentityAut" );
DeclareGlobalFunction( "FS_ConjAut" );
DeclareGlobalFunction( "FS_RestrictAut" );
DeclareGlobalFunction( "FS_InducedAutOnQuotient" );
DeclareGlobalFunction( "FS_InverseIso" );
DeclareGlobalFunction( "FS_ComposeHoms" );
DeclareGlobalFunction( "FS_TransportAut" );
DeclareGlobalFunction( "FS_OnImage" );
DeclareGlobalFunction( "FS_AutGroupByGenerators" );
DeclareGlobalFunction( "FS_Automizer" );
DeclareGlobalFunction( "FS_AutomizerGenerators" );
DeclareGlobalFunction( "FS_InnerAutGenerators" );
DeclareGlobalFunction( "FS_IsCentricIn" );
DeclareGlobalFunction( "FS_SubgroupInvariants" );
DeclareGlobalFunction( "FS_ComputeSubgroupInvariants" );
DeclareGlobalFunction( "FS_ClassPosition" );
## the registry of the S-conjugacy classes of subgroups of S met so far
## (FS_ClassRegistry) and the entry of a subgroup in it
DeclareAttribute( "FSClassRegistry", IsGroup, "mutable" );
DeclareAttribute( "FSRegistryEntry", IsGroup, "mutable" );
DeclareGlobalFunction( "FS_ClassRegistry" );
DeclareGlobalFunction( "FS_RegistryLookup" );
DeclareGlobalFunction( "FS_RegistryStore" );
DeclareGlobalFunction( "FS_SubgroupKey" );
DeclareGlobalFunction( "FS_KeyOf" );
DeclareGlobalFunction( "FS_RegistryPosition" );
DeclareGlobalFunction( "FS_IsQuaternionOrCyclic" );
DeclareGlobalFunction( "FS_IsStronglypSylow" );
DeclareGlobalFunction( "FS_SylowSubgroupSU3" );
DeclareGlobalFunction( "FS_IsHeisenbergOverSquareField" );
DeclareGlobalFunction( "FS_RadicalTest" );
DeclareGlobalFunction( "FS_FrattiniActionData" );
DeclareGlobalFunction( "FS_AutIsSolvable" );
DeclareAttribute( "FSFrattiniAction", IsGroup, "mutable" );
DeclareAttribute( "FSAutRec", IsGroup, "mutable" );
DeclareGlobalFunction( "FS_CheapProtoEssentialTest" );
DeclareGlobalFunction( "FS_LargestInvariantSubgroup" );
DeclareGlobalFunction( "FS_SubgroupsContaining" );
DeclareGlobalFunction( "FS_IsSylowIn" );
