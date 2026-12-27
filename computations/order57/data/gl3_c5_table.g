# GL(3,5) look-up table for cyclic T = <t> of order 5: the t-closures K (t in K = <t^K>, |K|_5 = 5, K <> T), one per C_{GL}(t)-class
GLTABLE_C5_3 := [
rec( Ttype := "C5", jordan := [ 2, 1 ], Tmats := [ [ [ 1, 1, 0 ], [ 0, 1, 0 ], [ 0, 0, 1 ] ] ], NT := 8000, incomplete := [  ],
   closures := [
     rec( size := 120, desc := "SL(2,5)", NKT := 20, irreducible := false, composition := [ 1, 2 ], gens := [ [ [ 1, 4, 0 ], [ 0, 1, 0 ], [ 0, 0, 1 ] ], [ [ 0, 2, 0 ], [ 2, 2, 0 ], [ 0, 0, 1 ] ], [ [ 4, 0, 0 ], [ 0, 4, 0 ], [ 0, 0, 1 ] ] ] ),
   ] ),
rec( Ttype := "C5", jordan := [ 3 ], Tmats := [ [ [ 1, 1, 0 ], [ 0, 1, 1 ], [ 0, 0, 1 ] ] ], NT := 400, incomplete := [  ],
   closures := [
     rec( size := 60, desc := "A5", NKT := 10, irreducible := true, composition := [ 3 ], gens := [ [ [ 0, 2, 3 ], [ 2, 0, 0 ], [ 2, 1, 0 ] ], [ [ 4, 4, 0 ], [ 0, 1, 0 ], [ 0, 0, 4 ] ] ] ),
   ] ),
];
