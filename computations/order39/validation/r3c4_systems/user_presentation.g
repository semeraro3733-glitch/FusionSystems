# A presentation of r3c4.124374 sent in Magma syntax on 1 December 2026, translated to GAP: it defines a group of order
# 3^9 isomorphic to r3c4.124374 (and not to r3c4.116444).  Run in this directory:
#   gap -q -b -l ";/home/user/FusionSystems/gap" user_presentation.g -c 'QUIT;' < /dev/null > user_presentation.out
SizeScreen([200,24]);
LoadPackage("anupq", false); LoadPackage("autpgrp", false);
F := FreeGroup("a","b","c","d","e","f","g","h","i");
a:=F.1; b:=F.2; c:=F.3; d:=F.4; e:=F.5; f:=F.6; g:=F.7; h:=F.8; i:=F.9;
rels := [
    a^3*i^-1*h^-1*g^-1*f^-2,
    b^-1*a^-1*b*a*d^-1,
    c^-1*a^-1*c*a*e^-1,
    d^-1*a^-1*d*a*f^-1,
    e^-1*a^-1*e*a*i^-1*h^-2*f^-1,
    f^-1*a^-1*f*a*h^-1,
    g^-1*a^-1*g*a*h^-1,
    h^-1*a^-1*h*a,
    i^-1*a^-1*i*a,
    b^3,
    c^-1*b^-1*c*b,
    d^-1*b^-1*d*b*g^-1,
    e^-1*b^-1*e*b*i^-1*h^-1*f^-1,
    f^-1*b^-1*f*b*h^-1,
    g^-1*b^-1*g*b*i^-1,
    h^-1*b^-1*h*b,
    i^-1*b^-1*i*b,
    c^3,
    d^-1*c^-1*d*c*i^-1*h^-1*f^-1,
    e^-1*c^-1*e*c*i^-1*h^-1*f^-1,
    f^-1*c^-1*f*c*h^-1,
    g^-1*c^-1*g*c*h^-1,
    h^-1*c^-1*h*c,
    i^-1*c^-1*i*c,
    d^3*i^-2,
    e^-1*d^-1*e*d,
    f^-1*d^-1*f*d,
    g^-1*d^-1*g*d,
    h^-1*d^-1*h*d,
    i^-1*d^-1*i*d,
    e^3*h^-2,
    f^-1*e^-1*f*e,
    g^-1*e^-1*g*e,
    h^-1*e^-1*h*e,
    i^-1*e^-1*i*e,
    f^3,
    g^-1*f^-1*g*f,
    h^-1*f^-1*h*f,
    i^-1*f^-1*i*f,
    g^3,
    h^-1*g^-1*h*g,
    i^-1*g^-1*i*g,
    h^3,
    i^-1*h^-1*i*h,
    i^3 ];
P := F / rels;
epi := EpimorphismPGroup( P, 3, 20 );
SPq := Image( epi );
Print( "largest 3-quotient of class <= 20: order 3^", LogInt( Size( SPq ), 3 ), "\n" );
# the pc presentation has 9 generators of relative order 3, so |P| <= 3^9; hence P = SPq if |SPq| = 3^9
S := PcGroupFpGroup( P );
Print( "PcGroupFpGroup: order 3^", LogInt( Size( S ), 3 ), "\n" );
Print( "rank ", RankPGroup( S ), ", nilpotency class ", NilpotencyClassOfGroup( S ), ", exponent ", Exponent( S ),
       ", |Z(S)| = ", Size( Centre( S ) ), ", |S'| = ", Size( DerivedSubgroup( S ) ), ", S' abelian: ", IsAbelian( DerivedSubgroup( S ) ),
       ", 3-class ", PClassPGroup( S ), "\n" );
r124374 := PcGroupCode( 26786984046675549817127557133730070943631723090530747057866296000047078268601253657, 3^9 );
r116444 := PcGroupCode( 26786983954486368319606936568217225296624744899284110052760252910017800918311780121, 3^9 );
Print( "isomorphic to r3c4.124374: ", IsIsomorphicPGroup( S, r124374 ), "\n" );
Print( "isomorphic to r3c4.116444: ", IsIsomorphicPGroup( S, r116444 ), "\n" );
