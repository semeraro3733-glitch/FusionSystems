#############################################################################
##
##  allfusion.gd           FusionSystems package
##
##  The classification of saturated fusion systems on a p-group.
##
DeclareGlobalFunction( "BorelSubgroups" );
DeclareGlobalFunction( "FS_RealizeBorel" );
DeclareGlobalFunction( "FS_PPrimeCovers" );
DeclareGlobalFunction( "FS_PPrimeSubgroupClasses" );
DeclareGlobalFunction( "FS_PPrimeSubgroupClassesByLattice" );
DeclareGlobalFunction( "FS_WriteBorelClasses" );
DeclareGlobalFunction( "FS_ReadBorelClasses" );
DeclareGlobalFunction( "FS_SmallerOrbitAction" );
DeclareGlobalFunction( "FS_AutModuloPCore" );
DeclareGlobalFunction( "FS_AllFusionSystemsSetup" );
DeclareGlobalFunction( "AllFusionSystems" );
DeclareGlobalFunction( "FS_IsCharacteristicIn" );
DeclareGlobalFunction( "FS_CharacteristicSubgroups" );
DeclareAttribute( "FSCharSubgroups", IsGroup, "mutable" );
DeclareGlobalFunction( "FS_CharacteristicSubgroupTest" );
DeclareGlobalFunction( "FS_IsConjugateInto" );
DeclareGlobalFunction( "FS_TransportedCandidates" );
DeclareGlobalFunction( "FS_BorelCompatibleCandidatesAtRep" );
DeclareGlobalFunction( "FS_FusionSystemsForBorel" );
DeclareGlobalFunction( "FS_ProtoClassAction" );
DeclareGlobalFunction( "FS_ComplementClassPerms" );
DeclareGlobalFunction( "FS_SubsystemRestrictions" );
DeclareGlobalFunction( "FS_AsHom" );
