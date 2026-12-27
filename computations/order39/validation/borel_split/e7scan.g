# The 14 heavy p9h groups (parent 2187#9106): which have an elementary abelian Stage 1a class of order 3^7 with
# |N_S(P) : P| = 9 (automizer group GL_7(3), too large for the package's enumeration), and its data: Jordan
# signatures of T#, dim C_P(T), dim [P, T], the e7r4 kind (scripts/e7r4.g), FS39_UBoundIncomplete.
#   run from order39: gap -q -b -o 3g -l ";$PWD/../../gap" validation/borel_split/e7scan.g
SetPrintFormattingStatus( "*stdout*", false );
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order39/scripts/stage2.g" ) );
codes := [ [ 128146, 103953559280657325663364120740112129 ], [ 131054, 51980740647770179884340358332023552 ],
  [ 131055, 3069202852670459064760930876675723888384 ], [ 131056, 3068994950833956577073022335860921075456 ],
  [ 131057, 80544408544612410420082877733768987133087488 ], [ 131075, 3069202852670459119291749784494286570241 ],
  [ 131076, 60411119749112645771689402445623853233735425 ], [ 131077, 80544408544612410688425636717481091401254657 ],
  [ 131078, 60411119749112646039991261757067952184100609 ], [ 131079, 1585355593383606074298491282433774989320459390721 ],
  [ 131080, 3068994950833956631603841243679483757313 ], [ 131081, 80542362478688471455845084813052209517823745 ],
  [ 131082, 60407027617264767306528298636766089466873601 ], [ 131083, 161083701924414972892885755197618134147663617 ] ];
for c in codes do
    S := PcGroupCode( c[2], 3^9 );
    cheap := FS38_Cheap( S );
    Ps := Filtered( List( cheap.cands, x -> SubgroupNC( S, GeneratorsOfGroup( x.E ) ) ), x -> IsElementaryAbelian( x ) and Size( x ) = 3^7 );
    Print( "#G p9.", c[1], ": Stage 1a candidates of orders ", List( cheap.cands, x -> Size( x.E ) ), ", |Z(S)| = 3^", LogInt( Size( Centre( S ) ), 3 ),
           ", elementary abelian of order 3^7: ", Length( Ps ), "\n" );
    for P in Ps do
        N := Normalizer( S, P );
        if Index( N, P ) <> 9 then Print( "#G   |N_S(P):P| = ", Index( N, P ), "\n" ); continue; fi;
        Tm := FS38_AutSMatrices( S, P, N );
        tg := GeneratorsOfGroup( Tm );
        Bm := BaseMat( Concatenation( List( tg, t -> t - t^0 ) ) );
        Zm := NullspaceMat( TransposedMat( Concatenation( List( tg, t -> TransposedMat( t - t^0 ) ) ) ) );
        Print( "#G   T elementary abelian ", IsElementaryAbelian( Tm ), ", signatures ", Collected( List( Filtered( AsList( Tm ), g -> not IsOne( g ) ), FS38_JordanSig ) ),
               ", dim C_P(T) ", Length( Zm ), ", dim [P,T] ", Length( Bm ), ", e7r4 kind ", IsElementaryAbelian( Tm ) and ForAll( Filtered( AsList( Tm ), g -> not IsOne( g ) ), g -> FS38_JordanSig( g ) = [ 4, 2, 0 ] ) and Length( Zm ) = 3,
               ", UBoundIncomplete ", FS39_UBoundIncomplete( S, P ), "\n" );
    od;
od;
Print( "#DONE\n" );
QUIT;
