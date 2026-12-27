#############################################################################
##
##  check_maxclass77.g   The groups S of maximal class of order 7^7 with gamma_1(S) not abelian: which of them have saturated systems F with O_7(F) = 1 and O^7(F) = F ?
##  usage (in this directory):   gap -q -b -o 2g -l ";../../../gap" -c 'IDS := [ 2394, 2396 ];' check_maxclass77.g < /dev/null        (or  FIRST := 1; LAST := 3000;  all numbers in the range, groups of other classes are skipped)
##
##  Theory (V. Grazian and C. Parker, Saturated fusion systems on p-groups of maximal class, Mem. Amer. Math. Soc. 307 (2025), cited as [GP]).  |S| = 7^7 and 7 is odd, so S is not exceptional (this is also tested:
##  gamma_1(S) = C_S( Z_2(S) )).  F = N_F( gamma_1(S) ) has O_7(F) > 1.  Otherwise [GP, Theorem C] applies: case (iii) needs |S| = 7^(6j+1) with j >= 2, in case (ii) O_7(F) = Z(S); so all essential subgroups are abelian pearls, 
##  E = < e, Z(S) >, e of order 7 outside gamma_1(S).  Then O_7(F) = 1 and O^7(F) = F, F is simple and exotic, Out_F(S) is a Hall 7'-subgroup of Out(S), cyclic of order 6, and as 7 is not divisible by 6 there is only one S-class of pearls.
##  An element al of order 6 of N_{Aut_F(E)}( Aut_S(E) ) that acts on S/gamma_1(S) as a acts on Z(S) as a^-1; it acts on gamma_1(S)/gamma_2(S) as b with a^5 b = a^-1, so b = 1.
##  C_S(e) = E, so the coset e gamma_2(S) is one S-class.  al normalizes only one maximal subgroup M_0 <> gamma_1(S), so E <= M_0, and all elements of M_0 outside gamma_2(S) have order 7.  Conversely, if S has an automorphism al of order 6
##  with the eigenvalues ( a, 1 ) and the elements of M_0 outside gamma_2(S) have order 7, then there is such a system F ([GP], the remark before Corollary 1.3), and it is unique up to isomorphism, because Hall 7'-subgroups of Out(S) are conjugate.
##  So S has exactly one system, or none.
##
Read( "common.g" ); LoadPackage( "autpgrp", false );;
MC7 := function( i ) local S, g1, D, A, gens, x, m, pairs, uni, a, e, r, s, y, M, ord, al, res, k, c, ex;
  S := SmallGroup( 7^7, i ); if NilpotencyClassOfGroup( S ) <> 6 then return fail; fi;
  D := DerivedSubgroup( S ); g1 := Centralizer( S, First( UpperCentralSeriesOfGroup( S ), U -> Size( U ) = 49 ) );
  if Size( g1 ) <> 7^6 or Size( D ) <> 7^5 or not IsSubset( LowerCentralSeriesOfGroup( S )[4], CommutatorSubgroup( g1, D ) ) then Error( "exceptional" ); fi;
  A := AutomorphismGroupPGroup( S ); gens := Concatenation( A.glAutos, A.agAutos ); x := First( GeneratorsOfGroup( S ), y -> not y in g1 ); m := First( GeneratorsOfGroup( g1 ), y -> not y in D ); pairs := []; uni := false; al := fail;
  # a: x -> x^e m^c mod D, m -> m^r mod D
  res := []; for a in gens do e := First( [ 1 .. 6 ], k -> Image( a, x )*x^-k in g1 ); r := First( [ 1 .. 6 ], k -> Image( a, m )*m^-k in D ); c := First( [ 0 .. 6 ], k -> x^-e*Image( a, x )*m^-k in D ); if fail in [ e, r, c ] then Error( "eigenvalues" ); fi;
    Add( res, [ e, r, c ] ); od;
  # the group induced on S/Phi(S): matrices [ [ e, c ], [ 0, r ] ] over GF(7)
  k := Group( List( res, t -> [ [ t[1], t[3] ], [ 0, t[2] ] ]*Z(7)^0 ), IdentityMat( 2, GF(7) ) ); uni := Size( k ) mod 7 = 0;
  ex := First( AsList( k ), t -> Order( t ) = 6 and t[2][2] = Z(7)^0 and Order( t[1][1] ) = 6 ); if ex = fail then return rec( abelian := IsAbelian( g1 ), size := Size( k ), uni := uni, al := false, ord := "-", sys := 0 ); fi;
  # the eigenvector of ex for the eigenvalue a: x m^k
  y := First( [ 0 .. 6 ], j -> ( [ 1, j ]*Z(7)^0 )*ex = ex[1][1]*[ 1, j ]*Z(7)^0 ); e := x*m^y; if Size( Centralizer( S, e ) ) <> 49 then Error( "centralizer" ); fi; ord := Order( e );
  return rec( abelian := IsAbelian( g1 ), size := Size( k ), uni := uni, al := true, ord := ord, sys := Number( [ ord ], t -> t = 7 and not IsAbelian( g1 ) ) ); end;;
if not IsBound( IDS ) then IDS := [ FIRST .. LAST ]; fi; MC_n := 0;; MC_a := 0;; MC_s := [];;
for i in IDS do r := MC7( i ); if r = fail then continue; fi; MC_n := MC_n+1; if r.abelian then MC_a := MC_a+1; fi; if r.sys > 0 then Add( MC_s, i ); fi;
  if r.al or Length( IDS ) < 100 then PrintTo( "*errout*", i, ": gamma_1 abelian ", r.abelian, ", order on S/Phi(S) ", r.size, ", automorphism (a,1) ", r.al, ", order of the elements ", r.ord, ", systems ", r.sys, "\n" ); fi; od;
PrintTo( "*errout*", "RESULT groups of maximal class ", MC_n, ", gamma_1 abelian ", MC_a, "\n" ); PrintTo( "*errout*", "RESULT one system each: ", MC_s, "\n" ); QUIT;
