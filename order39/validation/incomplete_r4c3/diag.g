# diagnosis of r4c3.246994975 / .246995025 (INCOMPLETE: abelian class C9 x 3^5 with T = 3^2)
for lab in [ "246994975", "246995025" ] do
  f := Concatenation( "work/recompute/r4c3.", lab, "_codes.txt" );
  code := Int( SplitString( SplitString( StringFile( f ), "\n" )[1], ";" )[5] );
  S := PcGroupCode( code, 3^9 );
  Print( lab, ": |Z(S)| = 3^", LogInt( Size( Centre( S ) ), 3 ), ", |S'| = 3^", LogInt( Size( DerivedSubgroup( S ) ), 3 ),
         ", |Phi(S)| = 3^", LogInt( Size( FrattiniSubgroup( S ) ), 3 ), ", Z(S) inv ", AbelianInvariants( Centre( S ) ), "\n" );
  cheap := FS38_Cheap( S );
  for c in cheap.cands do
    Ess := c.E; N := Normalizer( S, Ess );
    Print( "  cand |Ess| = 3^", LogInt( Size( Ess ), 3 ), " |N:Ess| = ", Index( N, Ess ), " normal ", IsNormal( S, Ess ), " abelian ", IsAbelian( Ess ),
           " inv ", AbelianInvariants( Ess ), " |Z(Ess)| = 3^", LogInt( Size( Centre( Ess ) ), 3 ), " |Phi(Ess)| = 3^", LogInt( Size( FrattiniSubgroup( Ess ) ), 3 ), "\n" );
    if IsAbelian( Ess ) and Exponent( Ess ) = 9 then
      W := Subgroup( Ess, List( Pcgs( Ess ), x -> x^0 ) );
      W := Group( Filtered( AsList( Ess ), x -> x^3 = One( Ess ) ) );
      Print( "    |W| = 3^", LogInt( Size( W ), 3 ), " |Ess:W| = ", Index( Ess, W ), "\n" );
      pc := Pcgs( W );
      gens := Filtered( GeneratorsOfGroup( N ), g -> not g in Ess );
      mats := List( gens, g -> List( pc, x -> ExponentsOfPcElement( pc, x^g ) * Z(3)^0 ) );
      T := Group( mats, IdentityMat( Length( pc ), GF(3) ) );
      Print( "    T on W: order ", Size( T ), " elab ", IsElementaryAbelian( T ), "\n" );
      nt := Filtered( AsList( T ), g -> not IsOne( g ) );
      Print( "    ranks (t-1) on W: ", Collected( List( nt, g -> RankMat( g - One( g ) ) ) ), "  ranks (t-1)^2: ", Collected( List( nt, g -> RankMat( ( g - One( g ) )^2 ) ) ), "\n" );
      CW := Intersection( W, Centralizer( S, N ) ); CE := Intersection( Ess, Centralizer( S, N ) );
      Print( "    dim C_W(T) = ", LogInt( Size( CW ), 3 ), " log|C_E(T)| = ", LogInt( Size( CE ), 3 ), " C_E(T) in W: ", IsSubset( W, CE ),
             " Phi(Ess) in C_W(T): ", IsSubset( CW, FrattiniSubgroup( Ess ) ), "\n" );
      # T on Ess/W and on Phi(Ess): trivial automatically; T on W/Phi(Ess)
    fi;
  od;
od;
QUIT;
