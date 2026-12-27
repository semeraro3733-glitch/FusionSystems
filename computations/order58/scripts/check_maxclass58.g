#############################################################################
##
##  check_maxclass58.g   Groups of maximal class of order 5^8 with gamma_1(S) not abelian: a direct check of Section 8 of ../THEORY.md, independent of Stage 1 and Stage 2.
##  usage (in this directory):   gap -q -b -o 1g -l ";../../../gap" -c 'FI := "list";' check_maxclass58.g < /dev/null        (FI: one id per line, see S58_GroupOfId in stage1a58.g)
##  For every group: the eigenvalues ( a, b ) of the generators of Aut(S) on S/gamma_1(S) and on gamma_1(S)/gamma_2(S), and the orders of the elements of S outside gamma_1(S)
##  (one order for every maximal subgroup M <> gamma_1(S), because e gamma_2(S) is one S-class).  By the theory S has systems with O_5(F) = 1, O^5(F) = F iff the pairs ( a, b ) generate
##  the group of the scalars of order 4 and some of these orders is 5.
##
Read( "stage1a58.g" ); LoadPackage( "autpgrp", false );;
MC_Check := function( id ) local S, g1, D, A, gens, pcgs, a, pairs, ord, m, e, M, x, cl, r;
  S := S58_GroupOfId( id ); g1 := Centralizer( S, First( UpperCentralSeriesOfGroup( S ), U -> Size( U ) = 25 ) ); D := DerivedSubgroup( S );
  if NilpotencyClassOfGroup( S ) <> 7 or Size( g1 ) <> 5^7 or Size( D ) <> 5^6 then Error( "maximal class" ); fi;
  A := AutomorphismGroupPGroup( S ); gens := Concatenation( A.glAutos, A.agAutos ); x := First( GeneratorsOfGroup( S ), y -> not y in g1 ); pairs := [];
  for a in gens do
    e := First( [ 1 .. 4 ], k -> Image( a, x )*x^-k in g1 ); m := First( GeneratorsOfGroup( g1 ), y -> not y in D ); r := First( [ 1 .. 4 ], k -> Image( a, m )*m^-k in D ); if e = fail or r = fail then Error( "eigenvalues" ); fi; AddSet( pairs, [ e, r ] ); od;
  ord := []; for M in MaximalSubgroups( S ) do if M = g1 then continue; fi; e := First( GeneratorsOfGroup( M ), y -> not y in g1 );
    if Size( Centralizer( S, e ) ) <> 5*Order( e ) and Size( Centralizer( S, e ) ) <> 25 then Error( "centralizer" ); fi; Add( ord, Order( e ) ); od;
  return rec( abelian := IsAbelian( g1 ), pairs := Set( pairs ), scalar := ForAll( pairs, p -> p[1] = p[2] ) and ForAny( pairs, p -> Order( Z(5)^0*p[1] ) = 4 ), orders := ord ); end;;
MC_L := Filtered( List( SplitString( StringFile( FI ), "\n" ), l -> SplitString( l, ";" ) ), w -> Length( w ) > 0 and w[1] <> "" );; MC_n := 0;;
for MC_w in MC_L do MC_r := MC_Check( MC_w[1] ); MC_s := MC_r.scalar and 5 in MC_r.orders and not MC_r.abelian; if MC_s then MC_n := MC_n+1; fi;
  PrintTo( "*errout*", MC_w[1], ": pairs ", MC_r.pairs, " orders ", MC_r.orders, " ", MC_s, "\n" ); od;
PrintTo( "*errout*", "groups: ", Length( MC_L ), ", with systems by the criterion: ", MC_n, "\n" ); QUIT;
