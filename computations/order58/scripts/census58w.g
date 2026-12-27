# usage: gap -q -b -o 2g -l ";../../../gap" -c 'KK := 6; IDS := [ 220, 244 ]; OUTFI := "x.txt"; TL := 50000;' census58w.g < /dev/null
# parents P of nilpotency class 2: classes of elements of order 4 in Aut(P), and for every type the eigenvalues on S and the number of invariant Y
LoadPackage( "FusionSystems", false );; LoadPackage( "anupq", false );; LoadPackage( "autpgrp", false );; Read( "gen58.g" ); Read( "weights58.g" ); R := fail;; cl := fail;; tot := 0;; nY := 0;; nc := 0;; big := 0;; c := 0;; A := 0;; b := 0;; comps := [];; wP := [];; ty := [];; ok := [];; t0 := 0;; dual := fail;;
out := OutputTextFile( OUTFI, true );; SetPrintFormattingStatus( out, false );; t00 := Runtime();;
for i in IDS do
  if Runtime()-t00 > TL then AppendTo( out, KK, "#", i, " not done (time limit of the part)\n" ); continue; fi;
  t0 := Runtime(); R := G58_Setup( SmallGroup( 5^KK, i ) ); if R.n < R.s then continue; fi;
  cl := G58_Classes( R, [ 4 ] ); tot := 0; nY := 0; nc := 0; big := 0; res := [];
  for c in cl do
    dual := g -> ImmutableMatrix( F5, TransposedMat( R.matM( R.h.from( g ) )^-1 ) ); A := dual( c[2] );
    comps := []; for mu in [ 0 .. 3 ] do b := NullspaceMat( A - (2*o5)^mu*A^0 ); if Length( b ) > 0 then Add( comps, [ ( 4-mu ) mod 4, Length( b ), RankMat( b*TransposedMat( R.Nm ) ) ] ); fi; od;
    wP := G58_WeightsP( R, c[2] );
    ty := Filtered( G58_Types( comps, R.s ), x -> x.number > 0 );
    ok := Filtered( ty, x -> ForAll( [ 2, 3, 4 ], j -> Sum( wP )[j] + x.wK[j] > 0 ) );
    AppendTo( out, "   ", KK, "#", i, " wP ", wP, " comps ", comps, " all ", Sum( ty, x -> x.number ), " types ", List( ok, x -> [ x.type, x.number ] ), "\n" );
    nY := nY + Sum( ok, x -> x.number ); if ok <> [] then nc := nc+1; big := Maximum( big, Maximum( List( ok, x -> x.number ) ) ); fi;
  od;
  AppendTo( out, KK, "#", i, " d", R.d, " c", R.c, " class ", R.class, " m ", R.m, " n ", R.n, " |G_V| ", R.orderGV, " classes ", Length( cl ), " allowed ", nc, " Y ", nY, " max ", big, " (", Runtime()-t0, " ms)\n" );
od;
CloseStream( out ); QUIT;
