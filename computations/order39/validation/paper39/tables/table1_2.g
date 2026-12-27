if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
L := [ [ "known.5", 259877299921675496885916698948077056 ], [ "p9.118625", 51975462881868402174190279190520576 ], [ "p9.119975", 792808675858289121235756761280338327989656357641 ], [ "p9.86074", 2341907314570962056561567094769779414593605472564998636194642517429007 ], [ "p9.86235", 1171102389096615338210787758271596122974014380765760174478796036647686 ], [ "p9.86254", 453778195113994021304484795352870672906415849156853406569955080524229278051087 ], [ "p9.86259", 2342026301832640191819326195766309902981945068151674218554484588161801 ], [ "p9.86658", 175811899696546677698043854976600335366905598002452732527120516922282970372748854835974 ], [ "p9.89817", 7802426674112859066156343481581682579584707974531840 ], [ "r3c4.116444", 26786983954486368319606936568217225296624744899284110052760252910017800918311780121 ], [ "r3c5.61011", 1340262257028439286334012431227328878290202278332515363402403222492706405566232866809584316210640642 ], [ "r4c5.23618", 6045486456788514310610563967027134808731250740000999916858194 ], [ "r4c5.23640", 118993309928180482235313307562496738361194636074345111662407084882 ] ];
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
