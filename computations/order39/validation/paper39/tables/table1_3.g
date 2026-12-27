if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
L := [ [ "known.6", 13649870709307318731008 ], [ "p9.118929", 51980743867406129000657924529980161 ], [ "p9.119983", 396404339464317693241067370986092901623816391433 ], [ "p9.86076", 4683755161198144889729294102500648286947983772238268309092824151362319 ], [ "p9.86247", 2268176529316215397795731557984388037504264155644727103031849423182041259322127 ], [ "p9.86256", 2268222629761405263559243271190737222541056548897942600840140820838470630648591 ], [ "p9.86644", 453686015299114477544340014728458390284517183417193976704680596782746915715840 ], [ "p9.86660", 878729132038869802882240153381379881045894328438228520106195300460151256264348687809286 ], [ "p9.90082", 3512652775123735746576832197286224093605892030599921570329199185104649 ], [ "r3c4.124374", 26786984046675549817127557133730070943631723090530747057866296000047078268601253657 ], [ "r4c4.6980491", 15609214722047111018821092750468303057778435004971794 ], [ "r4c5.23620", 6045486456788514310610563967027134808731250740018592102902610 ], [ "r6c3.52310", 5282461163869979421416446108416 ] ];
# Invariants of the groups of order 3^9 in Table 1 of addendum_39.tex: order of the centre, class, exponent, 3-rank, number of abelian
# maximal subgroups, sectional rank, d(S), 3-class and the parent S/P_{c-1}(S) (its order, and its number if it has order 3^6).
SizeScreen( [ 4096, 24 ] );
Read( FS_Repo( "order39/validation/systems_invariants/invariants_fast.g" ) );
for x in L do
    S := PcGroupCode( x[2], 3^9 ); r := FS39_FastInvariants( S ); p := PCentralSeries( S, 3 ); Q := S / p[ Length( p ) - 1 ];
    if Size( Q ) <= 729 then q := Concatenation( String( Size( Q ) ), "#", String( IdGroup( Q )[2] ) ); else q := String( Size( Q ) ); fi;
    Print( "T1 ", x[1], " | Z ", r.Z, " | rank3 ", r.rank3, " | class ", r.class, " | exp ", r.exponent, " | abmax ", r.abmax, " | secrank ", r.secrank, " | d ", r.d, " | 3-class ", Length( p ) - 1, " | parent ", q, " | ms ", r.ms, "\n" );
od;
QUIT;
