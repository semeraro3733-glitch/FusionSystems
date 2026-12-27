SetPrintFormattingStatus( "*stdout*", false );
S := PcGroupCode( 907279851954808665498987318711764616555833127880668451233480056372774557859595, 3^9 );
r := FS38_Cheap( S );
Print( "Stage 1a: ", r.status, "; candidate orders ", List( r.cands, c -> Size( c.E ) ), "\n" );
for c in r.cands do
    P := c.E;
    if Size( P ) = 2187 then
        N := Normalizer( S, P ); C := Centralizer( S, P );
        Q := N / P;
        Print( "P of order 2187: normal ", IsNormal( S, P ), ", |N_S(P)/P| = ", Size( Q ), ", cyclic ", IsCyclic( Q ),
               ", C_S(P) <= P ", IsSubset( P, C ), ", P abelian ", IsAbelian( P ), ", d(P) = ", RankPGroup( P ),
               ", |Z(P)| = ", Size( Centre( P ) ), ", |P'| = ", Size( DerivedSubgroup( P ) ), ", exp ", Exponent( P ),
               ", |Phi(P)| = ", Size( FrattiniSubgroup( P ) ), "\n" );
        A := AutomorphismGroupPGroup( P );
        Print( "|Aut(P)| = ", A.size, " = ", Collected( Factors( A.size ) ), "\n" );
    fi;
od;
QUIT;
