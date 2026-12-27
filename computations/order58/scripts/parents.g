# The possible parents of the groups of order 5^8: for every group P of order 5^k (k = 5, 6, 7) one line
#   k;number;rank d;5-class c;nilpotency class;rank m of the 5-multiplicator;rank n of the nucleus
# P has immediate descendants of order 5^8 iff n >= 8-k; these are the quotients of the 5-covering group P^* by the subspaces U of the
# multiplicator M with codimension 8-k and U + N = M.
# usage: gap -q -b -o 2g -l ";../../../gap" -c 'KK := 7; LO := 1; HI := 34297; OUTFI := "../data/parents_7.txt";' parents.g < /dev/null
LoadPackage( "anupq", false );; LoadPackage( "autpgrp", false );;
out := OutputTextFile( OUTFI, false );; SetPrintFormattingStatus( out, false );;
for i in [ LO .. HI ] do
  G := SmallGroup( 5^KK, i );; C := PqPCover( G );; c := PClassPGroup( G );;
  AppendTo( out, KK, ";", i, ";", RankPGroup( G ), ";", c, ";", NilpotencyClassOfGroup( G ), ";", Length( Pcgs( C ) )-KK, ";", LogInt( Size( PCentralSeries( C, 5 )[ c+1 ] ), 5 ), "\n" );
od;
CloseStream( out ); QUIT;
