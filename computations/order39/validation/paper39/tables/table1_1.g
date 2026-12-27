if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
L := [ [ "known.4", 259903703777976785330044350025367552 ], [ "p3.20223", 2344048816325124343432324650511301596082200700241168329195818159376140 ], [ "p9.119950", 1023396779626085802133615148959632329472 ], [ "p9.86070", 4683517216895617756044797175104653712396321483219223559056082746346255 ], [ "p9.86079", 4683814647273776673150418334349646930585899344493032439928666361301775 ], [ "p9.86252", 2268107394455100359065770541016312748152931339316312899102592153531864506313487 ], [ "p9.86258", 2268268719668815289379217282502787355035940508829930803924385226083051555662607 ], [ "p9.86657", 703024378914870505480047963288937032275613567003412431907277472251261260612599744969478 ], [ "p9.89816", 7801634046657061947113199906184517494209511685753600 ], [ "r2c8.3", 59495143631109732420191909427774566669542327833709658968065867646 ], [ "r3c5.39817", 1170923915758537894759335648479410202059849192015256542663491663591168 ], [ "r4c4.6984357", 307236173374053286183455568607467609081751746645191703318 ], [ "r4c5.23638", 118993309928180482235313307562496738361194636074345094070221040466 ] ];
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
