# SmallGroup(81,8), of order 3^4: 2 saturated fusion systems F with O_3(F) = 1 and O^3(F) = F.
# Read this file with ../load.g; the format is explained in ../README.md.
return rec(
order := 81,
name := "SmallGroup(81,8)",
code := 3484186,
systems := [
rec( number := 1, desc := "|Out_F(S)| = 2 (C2); essentials: 3^2 [1 S-class(es), N:E=3, Out_F(E) = SL(2,3) of order 24]",
     autS := [[[2,0,0,0],[0,2,0,2],[0,0,1,2],[0,0,0,2]]],
     ess := [
       rec( gens := [[1,0,0,0],[0,0,0,1]],
            auts := [[[2,0,0,0],[0,0,0,2]],[[2,0,0,1],[1,0,0,1]],[[0,0,0,1],[2,0,0,0]],[[1,0,0,2],[0,0,0,1]]] ) ] ),
rec( number := 2, desc := "|Out_F(S)| = 4 (C2 x C2); essentials: 3^2 [1 S-class(es), N:E=3, Out_F(E) = GL(2,3) of order 48]",
     autS := [[[1,0,0,0],[0,2,0,2],[0,0,2,0],[0,0,0,2]],[[2,0,0,0],[0,2,0,2],[0,0,1,2],[0,0,0,2]]],
     ess := [
       rec( gens := [[1,0,0,0],[0,0,0,1]],
            auts := [[[2,0,0,0],[0,0,0,2]],[[2,0,0,1],[1,0,0,1]],[[0,0,0,1],[2,0,0,0]],[[1,0,0,2],[0,0,0,1]],[[2,0,0,0],[0,0,0,1]]] ) ] )
] );
