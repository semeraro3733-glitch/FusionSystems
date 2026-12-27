# GL(2,5) look-up table for cyclic T = <t> of order 5: the t-closures K (t in K = <t^K>, |K|_5 = 5, K <> T), one per C_{GL}(t)-class
GLTABLE_C5_2 := [
rec( Ttype := "C5", jordan := [ 2 ], Tmats := [ [ [ 1, 1 ], [ 0, 1 ] ] ], NT := 80, incomplete := [  ],
   closures := [
     rec( size := 120, desc := "SL(2,5)", NKT := 20, irreducible := true, composition := [ 2 ], gens := [ [ [ 4, 0 ], [ 0, 4 ] ], [ [ 2, 3 ], [ 0, 3 ] ], [ [ 4, 2 ], [ 1, 2 ] ] ] ),
   ] ),
];
