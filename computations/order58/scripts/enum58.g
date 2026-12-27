#############################################################################
##
##  enum58.g    Enumeration of the groups S of order 5^8 to be tested (see ../THEORY.md):
##     mode "A": S of nilpotency class 3 with an automorphism al of order 4 such that 2, 3 and 4 in GF(5) are eigenvalues of al on S;
##     mode "B": S of nilpotency class at least 4 with an automorphism al of prime order r <> 5;
##     mode "C": the same with r = 2.
##  In the modes A and C the automorphism is also written: the file OUTFI.al has one line for every class which occurs in OUTFI:
##     k;number of P;r;index of the class;images of the generators 1..d of P^* (digits with respect to the pcgs of P^*)
##
##  usage: gap -q -b -o 3g -l ";../../../gap" -c 'KK := 6; IDS := [ 30, 34 ]; OUTFI := "x.txt"; LOGFI := "x.log"; G58_ORB := "..."; TL := 50000;' enum58.g < /dev/null
##
##  Every line of OUTFI is one orbit, i.e. one isomorphism class of pairs (S, class of <al> in Aut(P)):
##     k;number of P;mode;r;index of the class;eigenvalue multiplicities on S (order 4 only);size of the orbit;rows of Y (digits, basis of M^*)
##  LOGFI has one line per parent with the numbers; "TIMEOUT" lines name the parents not done.
##
LoadPackage( "FusionSystems", false );; LoadPackage( "anupq", false );; LoadPackage( "autpgrp", false );; Read( "gen58.g" ); Read( "weights58.g" ); Read( "gen58lin.g" ); Read( "orbits58.g" );
if not IsBound( MODES ) then MODES := [ "A", "B" ]; fi;
if not IsBound( alout ) then alout := fail; fi;
E58_Parent := function( k, i, modes, out, log )
  local R, t0, Gm, mode, cl, ic, c, D, wP, cw, ty, orb, x, n, res, cS, hit, G, lines, loglines, allines, used, al, types, w, l;
  lines := []; loglines := []; allines := [];
  t0 := Runtime(); R := G58L_Setup( SmallGroup( 5^k, i ) ); if R.n < R.s then AppendTo( log, "DONE ", k, " ", i, " 0\n" ); return; fi;
  # the last term of the lower central series that lies in M: gamma_{cl(P)+1}( P^* )
  G := LowerCentralSeries( R.C )[ R.class+1 ]; Gm := List( Pcgs( G ), g -> ExponentsOfPcElement( R.pc, g ){[ R.k+1 .. Length( R.pc ) ]}*o5 );
  if Gm = [] then Gm := [ ListWithIdenticalEntries( R.m, 0*o5 ) ]; fi; Gm := TransposedMat( Gm );
  types := function( D, c, mode )
    if mode <> "A" then return G58_AllTypes( D, R.s, x -> true ); fi;
    wP := Sum( G58L_WeightsP( R, c ) ); cw := List( G58_CompWeights( D ), x -> x[1] );
    return G58_AllTypes( D, R.s, function( t ) local w, j; w := ShallowCopy( wP ); for j in [ 1 .. Length( t ) ] do w[ cw[j]+1 ] := w[ cw[j]+1 ]+t[j]; od; return w[2] > 0 and w[3] > 0 and w[4] > 0; end ); end;
  for mode in modes do
    if mode = "A" and not R.class in [ 2, 3 ] then continue; fi;
    if mode in [ "B", "C" ] and R.class < 3 then continue; fi;
    # If P has class 3, then S has class 3 if and only if Y vanishes on gamma_4( P^* ) <= N.  As Y meets N^0 trivially, such a Y has dimension at most dim N - dim gamma_4( P^* ).
    # So there is nothing to do in mode A if s is larger, and in the modes B and C if gamma_4( P^* ) = 1.
    if R.class = 3 and ( ( mode = "A" and RankMat( Gm ) > R.n - R.s ) or ( mode <> "A" and IsZero( Gm ) ) ) then
      Add( loglines, Concatenation( String( k ), "#", String( i ), " mode ", mode, " excluded by the dimension of gamma_4 (", String( Runtime()-t0 ), " ms)" ) ); continue; fi;
    cl := G58L_Classes( R, First( [ [ "A", [ 4 ] ], [ "B", fail ], [ "C", [ 2 ] ] ], x -> x[1] = mode )[2] );
    n := 0; res := 0; used := 0;
    for ic in [ 1 .. Length( cl ) ] do c := cl[ic]; D := G58L_Dual( R, c ); ty := types( D, c, mode );
      if ty = [] then continue; fi;
      # the representative of the class is replaced by the matrix of an automorphism of P^* (only for classes with admissible types of subspaces, which do not depend on the representative)
      if mode <> "B" then x := c[3]; al := G58L_Auto( R, c ); if c[3] <> x then x := Sum( ty, y -> y.number ); D := G58L_Dual( R, c ); ty := types( D, c, mode ); if Sum( ty, y -> y.number ) <> x then Error( "types" ); fi; fi; fi;
      n := n + Sum( ty, x -> x.number ); orb := G58_Orbits( R, D, ty );
      for x in orb do hit := not IsZero( x.Y*Gm ); cS := R.class; if hit then cS := cS+1; fi;
        if ( mode = "A" and cS <> 3 ) or ( mode <> "A" and cS < 4 ) then continue; fi;
        if mode <> "B" and used <> ic then used := ic; Add( allines, Concatenation( String( k ), ";", String( i ), ";", String( c[1] ), ";", String( ic ), ";", JoinStringsWithSeparator( List( al, x -> G58L_Digits( R, x ) ), "," ) ) ); fi;
        res := res+1; w := "";
        if mode = "A" then hit := ShallowCopy( wP ); for cS in [ 1 .. Length( x.type ) ] do hit[ cw[cS]+1 ] := hit[ cw[cS]+1 ]+x.type[cS]; od; w := Concatenation( List( hit, String ) ); fi;
        Add( lines, Concatenation( String( k ), ";", String( i ), ";", mode, ";", String( c[1] ), ";", String( ic ), ";", w, ";", String( x.size ), ";",
          JoinStringsWithSeparator( List( x.Y, v -> Concatenation( List( v, z -> String( IntFFE( z ) ) ) ) ), "," ) ) ); od;
    od;
    Add( loglines, Concatenation( String( k ), "#", String( i ), " d", String( R.d ), " c", String( R.c ), " class ", String( R.class ), " m ", String( R.m ), " n ", String( R.n ), " mode ", mode,
      " classes ", String( Length( cl ) ), " subspaces ", String( n ), " groups ", String( res ), " (", String( Runtime()-t0 ), " ms)" ) );
  od;
  # all lines of a parent are written at its end
  for l in lines do AppendTo( out, l, "\n" ); od; for l in allines do AppendTo( alout, l, "\n" ); od; for l in loglines do AppendTo( log, l, "\n" ); od; AppendTo( log, "DONE ", k, " ", i, " ", Length( lines ), "\n" );
end;;
if IsBound( IDS ) then
  if IsBound( SEED ) then Reset( GlobalMersenneTwister, SEED ); Reset( GlobalRandomSource, SEED ); fi;
  out := OutputTextFile( OUTFI, true );; SetPrintFormattingStatus( out, false );; log := OutputTextFile( LOGFI, true );; SetPrintFormattingStatus( log, false );;
  alout := OutputTextFile( Concatenation( OUTFI, ".al" ), true );; SetPrintFormattingStatus( alout, false );; t00 := Runtime();;
  for i in IDS do if Runtime()-t00 > TL then AppendTo( log, KK, "#", i, " TIMEOUT\n" ); else E58_Parent( KK, i, MODES, out, log ); fi; od;
  AppendTo( log, "# done ", Runtime()-t00, " ms\n" ); CloseStream( out ); CloseStream( alout ); CloseStream( log ); QUIT;
fi;
