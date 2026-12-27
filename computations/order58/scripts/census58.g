# usage: gap -q -b -o 2g -l ";../../../gap" -c 'KK := 6; IDS := [ 220, 244 ]; ALL := false; OUTFI := "x.txt"; TL := 50000;' census58.g < /dev/null
# for every parent: the classes of elements al (order 4 if P has class 2 and ALL = false, otherwise prime order), the number of al-invariant Y
# and the order of the image of N(<al>) in GL(M)
LoadPackage( "FusionSystems", false );; LoadPackage( "anupq", false );; LoadPackage( "autpgrp", false );; Read( "gen58.g" );
out := OutputTextFile( OUTFI, true );; SetPrintFormattingStatus( out, false );; t00 := Runtime();;
for i in IDS do
  if Runtime()-t00 > TL then AppendTo( out, KK, "#", i, " not done (time limit of the part)\n" ); continue; fi;
  t0 := Runtime(); R := G58_Setup( SmallGroup( 5^KK, i ) );
  if R.n < R.s then continue; fi;
  rs := fail; if R.class = 2 and not ALL then rs := [ 4 ]; fi;
  cl := G58_Classes( R, rs );
  AppendTo( out, KK, "#", i, " d", R.d, " c", R.c, " class ", R.class, " m ", R.m, " n ", R.n, " |G_V| ", R.orderGV, " classes ", Length( cl ), " (", Runtime()-t0, " ms)\n" );
  for c in cl do
    D := G58_Dual( R, c[2] ); cnt := G58_Count( D, R.s ); if cnt = 0 then continue; fi; I := Size( Group( Concatenation( D.gens, [ IdentityMat( R.m, F5 ) ] ) ) );
    AppendTo( out, "   r ", c[1], " comps ", List( D.comps, x -> [ x.f, x.dim, x.dimN ] ), " Y ", cnt, " |H_M| ", I, " ratio ", Int( cnt*4/I ), "\n" );
  od;
  AppendTo( out, "   total time ", Runtime()-t0, " ms\n" );
od;
CloseStream( out ); QUIT;
