SetPrintFormattingStatus( "*stdout*", false );
Q := SmallGroup( PORD, PID );
PhiQ := FrattiniSubgroup( Q );
hom := NaturalHomomorphismByNormalSubgroup( Q, PhiQ );
V := Image( hom );
abmax := Filtered( MaximalSubgroups( Q ), IsAbelian );
Print( "abelian maximal subgroups: ", List( abmax, x -> [ Size( x ), IsElementaryAbelian( x ) ] ), "\n" );
for Wb in AllSubgroups( V ) do
    if Size( Wb ) = Size( V ) or Size( Wb ) = 1 then continue; fi;
    Eb := PreImage( hom, Wb );
    NE := Normalizer( Q, Eb );
    if NE = Eb then continue; fi;
    PhiE := FrattiniSubgroup( Eb );
    if not FS38_FaithfulOnFrattiniQuotient( NE, Eb, PhiE ) then continue; fi;
    a := AutomorphismGroupPGroup( Eb );
    if not FS38_RadicalTestGL( Eb, NE, PhiE, a )[1] then continue; fi;
    Print( "pass: |Ebar| = ", Size( Eb ), " idx ", Index( NE, Eb ), " Id ", IdGroup( Eb ), " elab ", IsElementaryAbelian( Eb ),
           " in an abelian maximal ", ForAny( abmax, A -> IsSubset( A, Eb ) ), " |Aut| = ", a.size, "\n" );
od;
QUIT;
