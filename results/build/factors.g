#############################################################################
##
##  factors.g   O^{p'}(F) for the fusion systems F on the factors of the direct products of order 5^7, 5^8, 7^6 and 7^7
##
##  usage (in computations/order58/scripts/):  gap -q -b -o 3g -l ";../../../gap" -c 'P := 5; N := 5;' ../../../results/build/factors.g < /dev/null > factors.5_5.out
##  with P, N = 5, 3;  5, 4;  5, 5;  7, 3;  7, 4.  The lines #PRIME of all runs are collected in factors.txt:
##      #PRIME  F_1  O^{p'}(F_1)
##  with the names of the fusion systems in the tables of the paper, and - if O^p( O^{p'}(F_1) ) is not O^{p'}(F_1), so that it is not in the lists.
##
##  PR_Load (products58.g) finds F^0 = O^{p'}(F) for every fusion system F in the lists for the groups of order P^N, tests if F^0 is saturated, and checks that the fusion systems
##  F with the same F^0 correspond to the classes of p'-subgroups of Aut( S, F^0 )/Aut_{F^0}(S).  F = F^0 if the subgroup is trivial.
##
FS76_P := P;  FS76_N := 8;  Read( "construct_products.g" );  SetPrintFormattingStatus( "*stdout*", false );
for r in PR_Load( P, N ) do if IsBound( PC_Names.( Concatenation( String( Size( r.X ) ), "_", String( r.id ) ) ) ) then
    k := PositionProperty( r.Deltas, D -> Size( D ) = 1 );
    for i in [ 1 .. Length( r.members ) ] do Print( "#PRIME ", PC_NameOf( r, r.members[i] ), " " );  if k = fail then Print( "-\n" ); else Print( PC_NameOf( r, r.members[k] ), "\n" ); fi; od;
fi; od;
Print( "#END ", P, "^", N, " ", Runtime(), " ms\n" );  QUIT_GAP();
