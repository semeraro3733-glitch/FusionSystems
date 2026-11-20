#############################################################################
##
##  closures.gd          FusionSystems package
##
##  t-closures for cyclic Out_S(P) of order p: the subgroups K of
##  G = Out(P) with t in K = <t^K> and |K|_p = p.  Every automizer candidate
##  H (Sylow p-subgroup <t> not normal) is H = K N_H(T) with K = <T^H> such
##  a closure (Frattini argument); the candidates K Q are formed from the
##  Borel data by FS_CandidatesFromClosures.
##
DeclareGlobalFunction( "FS_SubnormalClosure" );
DeclareGlobalFunction( "FS_ClosuresLattice" );
DeclareGlobalFunction( "FS_ClosuresDescent" );
DeclareGlobalFunction( "FS_ComplementsThroughPPrimeCore" );
DeclareGlobalFunction( "FS_ClosuresOverKbarDirect" );
DeclareGlobalFunction( "FS_LiftClosures" );
DeclareGlobalFunction( "FS_CyclicClosures" );
DeclareGlobalFunction( "FS_DedupConjugates" );

## cache for FS_CandidatesFromClosures: the normaliser N_{N(T)}(K) of a
## closure and the p'-subgroups of given orders
DeclareAttribute( "FSClosureData", IsGroup, "mutable" );

DeclareGlobalFunction( "FS_RadicalCandidates" );
