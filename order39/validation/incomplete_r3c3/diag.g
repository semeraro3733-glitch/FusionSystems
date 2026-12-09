# diagnosis of r3c3.367883 (INCOMPLETE: |G| = 2|GL_5(3)| for a candidate of order 3^7), 9 December 2026
line := First( SplitString( StringFile( "data/stage1a/r3c3/u123_codes.txt" ), "\n" ), l -> StartsWith( l, "367883;" ) );
code := Int( SplitString( line, ";" )[5] );
S := PcGroupCode( code, 3^9 );
Print( "r3c3.367883 (", line{[1..Minimum(Length(line),20)]}, "...): |Z(S)| = 3^", LogInt( Size( Centre( S ) ), 3 ), ", |S'| = 3^", LogInt( Size( DerivedSubgroup( S ) ), 3 ),
       ", |Phi(S)| = 3^", LogInt( Size( FrattiniSubgroup( S ) ), 3 ), ", Z(S) inv ", AbelianInvariants( Centre( S ) ), ", rank ", RankPGroup( S ),
       ", pclass ", PClassPGroup( S ), ", exp ", Exponent( S ), "\n" );
cheap := FS38_Cheap( S );
Print( "Stage 1a: ", List( cheap.cands, c -> Size( c.E ) ), "\n" );
for c in cheap.cands do
  Ess := c.E; N := Normalizer( S, Ess );
  Print( "  cand |Ess| = 3^", LogInt( Size( Ess ), 3 ), " |N:Ess| = ", Index( N, Ess ), " normal ", IsNormal( S, Ess ), " abelian ", IsAbelian( Ess ),
         " inv ", AbelianInvariants( Ess ), " |Z(Ess)| = 3^", LogInt( Size( Centre( Ess ) ), 3 ), " |Phi(Ess)| = 3^", LogInt( Size( FrattiniSubgroup( Ess ) ), 3 ),
         " N/Ess ", IdGroup( N / Ess ), " exp ", Exponent( Ess ), "\n" );
  if Size( Ess ) = 3^7 then
    # V1 = Ess/Phi(Ess)
    hom := NaturalHomomorphismByNormalSubgroup( Ess, FrattiniSubgroup( Ess ) );
    Q := Image( hom ); pcq := Pcgs( Q );
    gens := Filtered( GeneratorsOfGroup( N ), g -> not g in Ess );
    gens := List( RightTransversal( N, Ess ), g -> g );
    mats := List( gens, g -> List( pcq, x -> ExponentsOfPcElement( pcq, Image( hom, PreImagesRepresentative( hom, x )^g ) ) * Z(3)^0 ) );
    T := Group( mats, IdentityMat( Length( pcq ), GF(3) ) );
    nt := Filtered( AsList( T ), g -> not IsOne( g ) );
    Print( "    on Ess/Phi(Ess) = 3^", Length( pcq ), ": T of order ", Size( T ), " ranks (t-1): ", Collected( List( nt, g -> RankMat( g - One( g ) ) ) ),
           " ranks (t-1)^2: ", Collected( List( nt, g -> RankMat( ( g - One( g ) )^2 ) ) ), "\n" );
    if IsAbelian( Ess ) then
      W := Group( Filtered( AsList( Ess ), x -> x^3 = One( Ess ) ) );
      pc := Pcgs( W );
      mats := List( gens, g -> List( pc, x -> ExponentsOfPcElement( pc, x^g ) * Z(3)^0 ) );
      T := Group( mats, IdentityMat( Length( pc ), GF(3) ) );
      nt := Filtered( AsList( T ), g -> not IsOne( g ) );
      Print( "    on Omega_1 = 3^", Length( pc ), ": T of order ", Size( T ), " ranks (t-1): ", Collected( List( nt, g -> RankMat( g - One( g ) ) ) ),
             " ranks (t-1)^2: ", Collected( List( nt, g -> RankMat( ( g - One( g ) )^2 ) ) ), "\n" );
    fi;
    Print( "    |Aut(Ess)| = ", Size( AutomorphismGroup( Ess ) ), "\n" );
  fi;
od;
QUIT;
