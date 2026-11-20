#############################################################################
##
##  candidates.gd          FusionSystems package
##
##  Candidates for the automizers Aut_F(P) of proto-essential subgroups.
##
DeclareGlobalFunction( "FS_OutData" );
DeclareGlobalFunction( "FS_CandCount" );
DeclareAttribute( "FSSylowNormalizer", IsGroup, "mutable" );
DeclareAttribute( "FSSylowNormalizerClasses", IsGroup, "mutable" );
DeclareGlobalFunction( "FS_SylowNormalizerClass" );
DeclareGlobalFunction( "FS_ConjugacyInvariant" );
DeclareAttribute( "FSCoarseInvariant", IsGroup );
DeclareAttribute( "FSLayerInvariant", IsGroup );
DeclareGlobalFunction( "FS_LayerInvariant" );
DeclareGlobalFunction( "FS_SameLayerInvariant" );
DeclareGlobalFunction( "FS_SubgroupClassesWithPPart" );
DeclareGlobalFunction( "FS_LatticeFeasible" );
DeclareGlobalFunction( "ProtoEssentialAutomizerCandidates" );
DeclareGlobalFunction( "FS_FrameCandidates" );
DeclareGlobalFunction( "FS_AutBGenerators" );
DeclareGlobalFunction( "FS_BorelCompatibleCandidates" );
DeclareGlobalFunction( "FS_CandidatesFromClosures" );
DeclareGlobalFunction( "FS_RestrictedClosureCandidates" );
DeclareGlobalFunction( "FS_MaxenoughClosureCandidates" );
DeclareGlobalFunction( "FS_ClosureMeetsAutB" );
DeclareGlobalFunction( "FS_MaxenoughCoprimeCandidates" );
DeclareGlobalFunction( "FS_HallClassesOfSizes" );
DeclareGlobalFunction( "FS_OvergroupRestrictions" );
DeclareGlobalFunction( "FS_CoreCompatible" );
DeclareGlobalFunction( "FS_TransportCandidate" );

BindGlobal( "FS_Options", rec( latticeBound := 500000, solvableLatticeBound := 10^6, perfectBound := 10^11, tupleBound := 200000, subsystemBound := 64, closureLatticeBound := 1200000, closureDescentBound := 10^12,
    closureCosetBound := 200000, closureConjCache := 128, closureKeyCache := 4, closureListCache := 64, liftDirectBound := 10^8, coprimeFixedCosets := false, coprimeOrbitBound := 10^5, borelMethod := "auto", borelCoverBound := 20000, fullLatticeBound := 10^8, borelFilter := fail, autHandleHook := fail, lazyBorels := false, radicalTestByModule := true, borelListFile := fail, borelListTag := "", normalizerDegreeBound := 20000, registryByOrbits := true, registryOrbitBound := 2500, registryOrbitStore := 1500000, classActionBound := 16,
                               radicalLatticeBound := 500000, hallLatticeBound := 10^6, conjugateBound := 10^5, smallNormalizerBound := 2*10^5,
                               saturationTest := "complete" ) );
## FS_Diagnostics.incomplete is set to true whenever an enumeration of
## automizer candidates is known to be incomplete (see FS_CandidatesInGroup);
## callers may reset it before and inspect it after a computation.
BindGlobal( "FS_Diagnostics", rec( incomplete := false, messages := [] ) );
DeclareGlobalFunction( "FS_PSolubleCyclicCandidates" );
DeclareGlobalFunction( "FS_CandidatesInGroup" );
