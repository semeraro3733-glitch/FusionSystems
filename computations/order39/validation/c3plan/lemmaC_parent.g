# Lemma C (parent level): for a 3-class 2 parent Q and every subgroup Ebar of Q containing Phi(Q) (with N_Q(Ebar) > Ebar),
# is the image of N_Q(Ebar) in Aut(Ebar) free of non-inner elements of O_3(Aut(Ebar))?  (faithful on Ebar/Phi(Ebar)
# and FS38_RadicalTestGL).  If not, no E = preimage of Ebar in a descendant S can be essential with Z = P_2(S)
# Aut_F(E)-invariant.
#   run: gap scripts/unit1a.g -c 'PORD := 729; PID := 425;' work/c3plan/lemmaC_parent.g
SetPrintFormattingStatus( "*stdout*", false );
Q := SmallGroup( PORD, PID );
PhiQ := FrattiniSubgroup( Q );
hom := NaturalHomomorphismByNormalSubgroup( Q, PhiQ );
V := Image( hom );
res := [];
for Wb in AllSubgroups( V ) do
    if Size( Wb ) = Size( V ) or Size( Wb ) = 1 then continue; fi;
    Eb := PreImage( hom, Wb );
    NE := Normalizer( Q, Eb );
    if NE = Eb then continue; fi;
    PhiE := FrattiniSubgroup( Eb );
    fai := FS38_FaithfulOnFrattiniQuotient( NE, Eb, PhiE );
    rad := fail;
    if fai then a := AutomorphismGroupPGroup( Eb ); rad := FS38_RadicalTestGL( Eb, NE, PhiE, a )[1]; fi;
    Add( res, [ LogInt( Size( Eb ), 3 ), Index( NE, Eb ), fai, rad ] );
od;
Print( PORD, "#", PID, ": subgroups containing Phi(Q) [log|Ebar|, |N:Ebar|, faithful, radical ok]: ", Collected( res ), "\n" );
QUIT;
