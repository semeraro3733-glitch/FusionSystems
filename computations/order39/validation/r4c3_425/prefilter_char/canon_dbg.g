# debug: is the subgroup W of the package test canonical in S, in the candidates?  (one group)
Read( "validation/r4c3_425/prefilter_char/canon.g" );
l := SplitString( StringFile( "validation/r4c3_425/prefilter_char/canon_in.txt" ), "\n" )[1];
w := SplitString( l, ";" );
S := PcGroupCode( Int( w[5] ), 3^9 );
r := FS38_Cheap( S );
r := rec( status := r.status, inv := r.inv, cands := List( r.cands, function( c ) local d; d := ShallowCopy( c ); d.E := SubgroupNC( S, GeneratorsOfGroup( c.E ) ); return d; end ) );
f := FS39_Pattern32Filter( S, r ); if f <> fail and f.status <> "reject" then r := f.cheap; fi;
g := FS39_E34Filter( S, r ); if g <> fail and g.status <> "reject" then r := g.cheap; fi;
protos := List( r.cands, c -> c.E );
found := FS39_CharSubgroupsFound( protos, S );
P2 := PCentralSeries( S, 3 )[3];
Print( "orders: Z(S) ", Size( Centre( S ) ), " Z2(S) ", Size( UpperCentralSeries( S )[ Length( UpperCentralSeries( S ) ) - 2 ] ),
       " P2 ", Size( P2 ), " Z(S) cap P2 ", Size( Intersection( Centre( S ), P2 ) ), " Z2 cap P2 ",
       Size( Intersection( UpperCentralSeries( S )[ Length( UpperCentralSeries( S ) ) - 2 ], P2 ) ), "\n" );
Print( "upper central series orders ", List( UpperCentralSeries( S ), Size ), " lower ", List( LowerCentralSeries( S ), Size ),
       " pcentral ", List( PCentralSeries( S, 3 ), Size ), "\n" );
LS := CanonicalSubgroups39( S );
Print( "canonical in S: ", Length( LS ), " subgroups, orders ", Collected( List( LS, Size ) ), "\n" );
Print( "found: ", List( found, Size ), "; Agemo(S) ", Size( Agemo( S, 3 ) ), " Agemo(S) cap Z ", Size( Intersection( Agemo( S, 3 ), Centre( S ) ) ),
       " Agemo(Phi) ", Size( Agemo( FrattiniSubgroup( S ), 3 ) ), " [Agemo(S),S] ", Size( CommutatorSubgroup( Agemo( S, 3 ), S ) ), "\n" );
Print( "Aut(S) order ", Size( FS_AutHandle( S ).group ), "\n" );
for EC in protos do
    LE := CanonicalSubgroups39( EC );
XX
           Size( DerivedSubgroup( E ) ), " ; canonical: ", Length( LE ), " orders ", Collected( List( LE, Size ) ), "\n" );
    for W in found do
        Print( "   W of order ", Size( W ), ": in LS ", ForAny( LS, X -> X = W ), ", in LE ", ForAny( LE, X -> X = W ),
               ", W <= Z(E) ", IsSubset( Centre( EC ), W ), ", W <= Z(S) ", IsSubset( Centre( S ), W ),
               ", W = Z(S) cap P2 ", W = Intersection( Centre( S ), P2 ), ", W = [P2,S] ", W = CommutatorSubgroup( P2, S ), "\n" );
    od;
od;
QUIT;
