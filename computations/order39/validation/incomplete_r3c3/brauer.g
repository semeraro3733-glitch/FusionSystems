# The 3-modular Brauer character degrees of A6, 2.A6 = SL_2(9) and M11 (CTblLib), and the number of classes of elements
# of order 3 (9 December 2026; README.md, steps 4 and 5).  Run with:  gap -q -b -o 1g validation/incomplete_r3c3/brauer.g < /dev/null
Print( "ctbllib: ", LoadPackage( "ctbllib" ), "\n" );
for nam in [ "A6", "2.A6", "M11" ] do
    t := CharacterTable( nam );
    b := t mod 3;
    Print( nam, " mod 3: degrees ", List( Irr( b ), x -> x[1] ), "\n" );
    Print( "   classes of elements of order 3: ", Number( OrdersClassRepresentatives( t ), o -> o = 3 ), "\n" );
od;
QUIT;
