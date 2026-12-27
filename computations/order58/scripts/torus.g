#############################################################################
##
##  torus.g    Rule (N8): the torus of the automizer of an F-essential subgroup comes from Aut(S).  Theory: Section 9 of ../THEORY.md.  For the orders 5^8 and 7^7 (p = FS76_P >= 5).
##
##  Let E be F-essential, T = N_S(E)/E, V = E/Phi(E), L = O^{p'}(Out_F(E)), and suppose (ext): no F-essential subgroup contains an Aut_F(S)-conjugate of N_S(E).  Then every element of N_L(T) of order prime to p
##  is induced by an element al of Aut_F(S) of the same order that normalizes E (Lemma 9).
##  (N8)   If E has natural type, then L = SL_2(p), and there is an al of order p-1 in Aut(S) which normalizes E and acts on V/C_V(T), [V,T], C_V(T)/[V,T], Phi(E) and T as a, a^-1, 1, 1, a^-2, where a generates GF(p)^*.
##  (N8')  If |T| = p^2 and L = SL_2(p^2) or PSL_2(p^2), then there is an al in Aut(S) of order p^2-1 or (p^2-1)/2, respectively, which normalizes E and acts on T as an element of order (p^2-1)/2.  If [V,T,T] = 0, then L = SL_2(p^2):  over the
##         algebraic closure the irreducible modules of L are the products L(i) x L(j)^(p), with i+j even for PSL_2(p^2), and T acts quadratically only on L(0), L(1) and L(1)^(p).
##
##  TT_Test( S, a, E ) decides whether Aut(S) contains such an element al; a = AutomorphismGroupPGroup( S ).  Aut(S) acts on S/Phi(S) with a p-group as kernel, so the conjugacy classes of the p'-elements of Aut(S) correspond to the classes of
##  the p'-elements of the image M of Aut(S) in GL( S/Phi(S) ).  For a representative al of every class of the elements of order p-1 (respectively p^2-1, (p^2-1)/2) of M the program looks at all members of the class of E under Aut(S) that are normalized by al.
##
TT_Key := function( S, U ) return CanonicalPcgs( InducedPcgs( Pcgs( S ), U ) ); end;
TT_Mat := function( mp, f ) return List( mp, x -> ExponentsOfPcElement( mp, ImagesRepresentative( f, x ) )*Z( FS76_P )^0 ); end;
# representatives al (automorphisms of S of order n) of the classes of elements of order n of the image of Aut(S) in GL( S/Phi(S) )
TT_Reps := function( S, a, orders )
  local p, F, d, mp, gens, mats, G, act, P, epi, res, c, w, al, i; p := FS76_P; F := GF( p ); mp := ModuloPcgs( S, FrattiniSubgroup( S ) ); d := Length( mp ); gens := Concatenation( a.glAutos, a.agAutos );
  mats := List( gens, f -> ImmutableMatrix( F, TT_Mat( mp, f ) ) ); if mats = [] then return []; fi; G := Group( mats, IdentityMat( d, F ) ); act := ActionHomomorphism( G, Filtered( Elements( F^d ), v -> not IsZero( v ) ), OnRight );
  P := Group( List( mats, m -> ImagesRepresentative( act, m ) ), () ); epi := EpimorphismFromFreeGroup( P ); res := [];
  for c in ConjugacyClasses( P ) do if Order( Representative( c ) ) in orders then w := PreImagesRepresentative( epi, Representative( c ) ); al := MappedWord( w, GeneratorsOfGroup( PreImagesRange( epi ) ), gens );
      for i in [ 1 .. 12 ] do al := al^p; od;  # p^12 = 1 modulo p^2-1, and the kernel has exponent dividing p^12
      Add( res, rec( n := Order( Representative( c ) ), al := al ) ); fi; od;
  return rec( size := Size( P ), reps := res ); end;
# the members of the class of E under Aut(S)
TT_Orbit := function( S, a, E )
  local gens, seen, orb, i, f, U, k; gens := Concatenation( a.glAutos, a.agAutos ); orb := [ E ]; seen := [ TT_Key( S, E ) ]; i := 1;
  while i <= Length( orb ) do for f in gens do U := Subgroup( S, List( GeneratorsOfGroup( orb[i] ), x -> ImagesRepresentative( f, x ) ) ); k := TT_Key( S, U ); if not k in seen then AddSet( seen, k ); Add( orb, U ); fi; od; 
    for f in GeneratorsOfGroup( S ) do U := orb[i]^f; k := TT_Key( S, U ); if not k in seen then AddSet( seen, k ); Add( orb, U ); fi; od; i := i+1; od; return orb; end;
TT_Act := function( al, X, Y ) local mp; mp := ModuloPcgs( X, Y ); return TT_Mat( mp, al ); end;    # matrix of al on the section X/Y
TT_Scalar := function( m, c ) return Length( m ) = 0 or m = c*IdentityMat( Length( m ), GF( FS76_P ) ); end;
TT_Test := function( S, a, E )
  local p, N, idx, orb, reps, r, U, NU, al, n, PU, t, CV, VT, b, k, ok, m, mp, mats; p := FS76_P; N := Normalizer( S, E ); idx := Index( N, E ); if idx = p then n := [ p-1 ]; elif idx = p^2 then n := [ p^2-1 ]; if not IsSubset( FrattiniSubgroup( E ), CommutatorSubgroup( CommutatorSubgroup( E, N ), N ) ) then Add( n, (p^2-1)/2 ); fi; else return rec( ok := fail ); fi;
  reps := TT_Reps( S, a, n ); orb := TT_Orbit( S, a, E ); k := 0; ok := false;
  for r in reps.reps do al := r.al; for U in orb do if ForAny( GeneratorsOfGroup( U ), x -> not ImagesRepresentative( al, x ) in U ) then continue; fi; k := k+1; NU := Normalizer( S, U );
      if idx = p^2 then m := TT_Act( al, NU, U ); if Order( m ) = (p^2-1)/2 then ok := true; fi;
      else PU := FrattiniSubgroup( U ); t := First( GeneratorsOfGroup( NU ), x -> not x in U ); VT := ClosureGroup( PU, List( GeneratorsOfGroup( U ), u -> Comm( u, t ) ) );
        mp := ModuloPcgs( U, PU ); mats := List( mp, x -> ExponentsOfPcElement( mp, x^t )*Z(p)^0 )-IdentityMat( Length( mp ), GF( p ) ); CV := ClosureGroup( PU, List( NullspaceMat( mats ), v -> PcElementByExponents( mp, List( v, IntFFE ) ) ) );
        if Index( U, CV ) <> p then return rec( ok := fail ); fi; b := TT_Act( al, U, CV )[1][1];
        if Order( b ) = p-1 and TT_Scalar( TT_Act( al, VT, PU ), b^-1 ) and TT_Scalar( TT_Act( al, NU, U ), b^-2 ) and TT_Scalar( TT_Act( al, CV, VT ), b^0 ) and ForAll( GeneratorsOfGroup( PU ), x -> ImagesRepresentative( al, x ) = x ) then ok := true; fi; fi;
      if ok then return rec( ok := true, orbit := Length( orb ), M := reps.size, al := al, U := U ); fi; od; od;
  return rec( ok := false, orbit := Length( orb ), M := reps.size, classes := Length( reps.reps ), normalized := k ); end;
