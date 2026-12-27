# GL(3,7) look-up table for cyclic T = <t> of order 7: the t-closures K (t in K = <t^K>, |K|_7 = 7, K <> T), one per C_{GL}(t)-class
GLTABLE_C7_3 := [
rec( Ttype := "C7", jordan := [ 2, 1 ], Tmats := [ [ [ 1, 1, 0 ], [ 0, 1, 0 ], [ 0, 0, 1 ] ] ], NT := 74088, incomplete := [  ],
   closures := [
     rec( size := 336, desc := "SL(2,7)", NKT := 42, irreducible := false, composition := [ 2, 1 ], gens := [ [ [ 4, 2, 0 ], [ 2, 3, 0 ], [ 0, 0, 1 ] ], [ [ 4, 4, 0 ], [ 0, 2, 0 ], [ 0, 0, 1 ] ], [ [ 6, 0, 0 ], [ 0, 6, 0 ], [ 0, 0, 1 ] ] ] ),
   ] ),
rec( Ttype := "C7", jordan := [ 3 ], Tmats := [ [ [ 1, 1, 0 ], [ 0, 1, 1 ], [ 0, 0, 1 ] ] ], NT := 1764, incomplete := [  ],
   closures := [
     rec( size := 168, desc := "PSL(3,2)", NKT := 21, irreducible := true, composition := [ 3 ], gens := [ [ [ 0, 3, 4 ], [ 2, 0, 0 ], [ 2, 1, 0 ] ], [ [ 4, 5, 0 ], [ 0, 1, 0 ], [ 0, 0, 2 ] ] ] ),
   ] ),
];
