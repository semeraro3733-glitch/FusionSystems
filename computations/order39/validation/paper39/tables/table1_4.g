if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
L := [ [ "p3.20218", 118975179457523848050666990719050125173047357086503512180778272512 ], [ "p9.118932", 103953562634430567056415357686907649 ], [ "p9.86064", 3023127021967657511797459816803098188858972950487167588240134 ], [ "p9.86078", 3022666390091021399598002302962120276837012963842565730863881 ], [ "p9.86250", 2268153484362510384885744552328362941053819883535255701722096192050035647195919 ], [ "p9.86257", 2268130439408805371975757546672337784197371027138829700877080903793046619564815 ], [ "p9.86654", 1405968396879467818748562616454103930650082778203088252710499805119219993673588675590918 ], [ "p9.86661", 351516655542247194502088886043056756637829609941056763058965510744699936822982789184262 ], [ "p9.90184", 9067385010050725389408464186406119765740077071892460363975433 ], [ "r3c5.115488", 7802030390538360564214224574622300538858835198113103 ], [ "r4c4.6981759", 307236173374053286183455568607467609080712945651454982934 ], [ "r4c5.23622", 6045486456788514310610563967027134808731250740036184288947026 ], [ "known.3", 1981659270494882747045198593995360383660639263744 ] ];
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
