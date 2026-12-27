Read( "par39.g" );
LoadPackage( "anupq", false );
for pid in [ 453, 469, 440 ] do
    Qs := MakeQs39( pid );
    pcs := Pcgs( Qs );
    M := SubgroupNC( Qs, pcs{[ 7 .. 18 ]} );
    Q := Qs / M;
    nuc := PCentralSeries( Qs, 3 )[3];
    Print( pid, ": |Qs| = 3^", LogInt( Size( Qs ), 3 ), ", IdGroup(Qs/M) = ", IdGroup( Q ),
           ", |PqPCover| = 3^", LogInt( Size( PqPCover( SmallGroup( 729, pid ) ) ), 3 ),
           ", M central el.ab. ", IsElementaryAbelian( M ) and IsSubset( Centre( Qs ), M ),
           ", nucleus = <m1..m4>: ", nuc = SubgroupNC( Qs, pcs{[ 7 .. 10 ]} ), "\n" );
    # relators evaluate to the basis of M
    rel := Relators39( pid, pcs{[ 1 .. 4 ]} );
    Print( "   relators = m1..m12: ", rel = pcs{[ 7 .. 18 ]}, "\n" );
    # random descendants
    for t in [ 1 .. 3 ] do
        P := RandomP39(); S := MakeS39( pid, P );
        Print( "   S: |S| = 3^", LogInt( Size( S ), 3 ), ", rank ", RankPGroup( S ), ", p-class ", PClassPGroup( S ),
               ", S/P_2 = ", IdGroup( S / PCentralSeries( S, 3 )[3] ), ", |P_2| = ", Size( PCentralSeries( S, 3 )[3] ), "\n" );
    od;
od;
QUIT;
