# GL(2,7) look-up table for cyclic T = <t> of order 7: the t-closures K (t in K = <t^K>, |K|_7 = 7, K <> T), one per C_{GL}(t)-class
GLTABLE_C7_2 := [
rec( Ttype := "C7", jordan := [ 2 ], Tmats := [ [ [ 1, 1 ], [ 0, 1 ] ] ], NT := 252, incomplete := [  ],
   closures := [
     rec( size := 336, desc := "SL(2,7)", NKT := 42, irreducible := true, composition := [ 2 ], gens := [ [ [ 3, 2 ], [ 2, 4 ] ], [ [ 4, 0 ], [ 3, 2 ] ], [ [ 6, 0 ], [ 0, 6 ] ] ] ),
   ] ),
];
