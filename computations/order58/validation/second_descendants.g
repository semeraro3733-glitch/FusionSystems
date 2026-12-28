#############################################################################
##
##  second_descendants.g    Second enumeration of the groups S of order 5^8 (results: second_enumeration.txt), first way: ALL immediate descendants
##                          of order 5^8 of the parents P = SmallGroup( 5^k, i ), and the numbers of pairs ( S, class of <al> in Aut(S) ).
##
##  It is started by second_descendants.py, which also contains the filter between the two steps:
##     gap -q -b -o 2500m -c 'STEP := "library"; PARENTS := [ [ k, i ], ... ];' second_descendants.g
##         the pq program (package ANUPQ) writes the library of all immediate descendants of order 5^8 of every P; it is moved to ./lib_<k>_<i>
##     gap -q -b -o 2500m -c 'STEP := "pipe"; PARENTS := [ [ k, i ] ]; DIR := "...";' second_descendants.g
##         the same for one parent; the pq program works in the directory DIR, where GAP_library is a named pipe
##     gap -q -b -o 3g -c 'STEP := "pairs"; FILES := [ [ k, i, "library file" ], ... ]; BOTH := false;' second_descendants.g
##         the numbers of pairs for the groups in these files
##  Output: lines "L;k;i;nilpotency class of P;rank of P;ms" and "N;k;i;groups;A;C;differences;ms", at the end the line "END".
##
##  A = number of pairs with S of class 3 and al of order 4 such that 2, 3 and 4 in GF(5) are eigenvalues of al on S (the sections of the lower exponent-5 central series),
##  C = number of pairs with S of class at least 4 and al of order 2.  The classes are counted in the group G which Aut(S) induces on S/Phi(S); the kernel of Aut(S) -> G is a 5-group.
##  The generators of Aut(S) are given by the pq program.  BOTH := true: also AutomorphismGroupPGroup (package AutPGrp), and "differences" is the number of groups S with a different result.
##
LoadPackage( "anupq", false );; LoadPackage( "autpgrp", false );; SizeScreen( [ 4000, 100 ] );; F5 := GF( 5 );; one := One( F5 );; VECS := [];;
SD_Vectors := function( d ) if not IsBound( VECS[d] ) then VECS[d] := Filtered( Elements( F5^d ), v -> not IsZero( v ) ); fi; return VECS[d]; end;;
# generators of Aut(S): records mat (the action on S/Phi(S)), hom (function that returns the automorphism)
SD_GensPq := function( S ) local r, pc, d; r := ANUPQAutomorphisms( S ); pc := Pcgs( S ); d := Length( r.gens ); if d <> RankPGroup( S ) then Error( "rank" ); fi;
  return List( r.otherAutos, im -> rec( mat := ImmutableMatrix( F5, List( im, y -> ExponentsOfPcElement( pc, y ){[1..d]}*one ) ), hom := function() return ANUPQauto( S, r.gens, im ); end ) ); end;;
SD_GensAut := function( S ) local a, mp; a := AutomorphismGroupPGroup( S ); mp := ModuloPcgs( S, FrattiniSubgroup( S ) );
  return List( Concatenation( a.glAutos, a.agAutos ), f -> rec( mat := ImmutableMatrix( F5, List( mp, x -> ExponentsOfPcElement( mp, ImagesRepresentative( f, x ) )*one ) ), hom := function() return f; end ) ); end;;
# [ A, C ] for one group S of class cl
SD_Pairs := function( S, cl, g ) local d, G, cc, epi, ser, n, seen, c, x, al, ex, i, j, w, A, vecs; if g = [] then return [ 0, 0 ]; fi; d := RankPGroup( S ); vecs := SD_Vectors( d ); G := Group( List( g, m -> Permutation( m.mat, vecs, OnRight ) ), () );
  if Size( G ) mod 2 <> 0 or ( cl = 3 and Size( G ) mod 4 <> 0 ) then return [ 0, 0 ]; fi; cc := ConjugacyClasses( G ); if cl >= 4 then return [ 0, Number( cc, c -> Order( Representative( c ) ) = 2 ) ]; fi;
  cc := Filtered( cc, c -> Order( Representative( c ) ) = 4 ); if cc = [] then return [ 0, 0 ]; fi; epi := EpimorphismFromFreeGroup( G ); ser := PCentralSeries( S, 5 ); n := 0; seen := [];
  for c in cc do x := Representative( c ); if ForAny( seen, y -> x^-1 in y ) then continue; fi; Add( seen, c );      # <x> and not x is counted
    al := MappedWord( PreImagesRepresentative( epi, x ), GeneratorsOfGroup( PreImagesRange( epi ) ), List( g, m -> m.hom() ) ); for i in [ 1 .. 12 ] do al := al^5; od;      # an automorphism of order 4 which induces x
    ex := []; for i in [ 1 .. Length( ser )-1 ] do w := ModuloPcgs( ser[i], ser[i+1] ); A := List( w, y -> ExponentsOfPcElement( w, ImagesRepresentative( al, y ) )*one ); for j in [ 0 .. 3 ] do if RankMat( A-(2*one)^j*A^0 ) < Length( A ) then AddSet( ex, j ); fi; od; od;
    if IsSubset( ex, [ 1, 2, 3 ] ) then n := n+1; fi; od; return [ n, 0 ]; end;;
SD_File := function( k, i, file ) local t, S, cl, r, n, m, dif; t := Runtime(); n := [ 0, 0 ]; m := 0; dif := 0;
  for S in PqList( file ) do if Size( S ) <> 5^8 then continue; fi; m := m+1; cl := NilpotencyClassOfGroup( S ); if cl < 3 then continue; fi;
    r := SD_Pairs( S, cl, SD_GensPq( S ) ); if BOTH and SD_Pairs( S, cl, SD_GensAut( S ) ) <> r then dif := dif+1; fi; n := n+r; od;
  Print( "N;", k, ";", i, ";", m, ";", n[1], ";", n[2], ";", dif, ";", Runtime()-t, "\n" ); end;;
if STEP = "pairs" then for x in FILES do SD_File( x[1], x[2], x[3] ); od;
else
  # PqDescendants would read the library into GAP at the end: this is replaced by moving the file (or by nothing)
  NAME := "";; MakeReadWriteGlobal( "PqList" );; PqList := function( file ) if STEP = "library" then Exec( Concatenation( "mv '", file, "' ./lib_", NAME ) ); fi; return []; end;;
  if STEP = "pipe" and ANUPQDirectoryTemporary( DIR ) = fail then Error( "directory" ); fi;
  for x in PARENTS do NAME := Concatenation( String( x[1] ), "_", String( x[2] ) ); P := SmallGroup( 5^x[1], x[2] ); t := NanosecondsSinceEpoch(); PqDescendants( P : StepSize := 8-x[1], ClassBound := PClassPGroup( P )+1 );
    Print( "L;", x[1], ";", x[2], ";", NilpotencyClassOfGroup( P ), ";", RankPGroup( P ), ";", QuoInt( NanosecondsSinceEpoch()-t, 10^6 ), "\n" ); od;
fi;
Print( "END\n" ); QUIT_GAP();
