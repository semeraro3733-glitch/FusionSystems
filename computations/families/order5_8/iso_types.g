# the groups S_b for five values of b: order, class, |Aut(S)|
# usage: gap -q -b -o 3g iso_types.g < /dev/null   (in this directory)
Read( "lib.g" );
for bb in [ [Zero(F),"0"],[w0^0,"1"],[w0,"w"],[w0^2,"w^2"],[w0^3,"w^3"] ] do
  S:=mk(bb[1]); A:=AutomorphismGroupPGroup(S);
  Print("b = ",bb[2]," order 5^",Length(Pcgs(S))," class ",NilpotencyClassOfGroup(S)," exp ",Exponent(S)," |Z| ",Size(Centre(S)),
   " |S'| ",Size(DerivedSubgroup(S))," |Aut| = 5^",Number(Factors(A.size),x->x=5)," * ",A.size/5^Number(Factors(A.size),x->x=5),
   " |C_S(Z_2)| ",Size(Centralizer(S,UpperCentralSeriesOfGroup(S)[Length(UpperCentralSeriesOfGroup(S))-2])),"\n");
od;
QUIT;
