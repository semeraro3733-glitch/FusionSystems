# usage: gap -q -b -o 3g family2_run.g < /dev/null > family2.out      each entry: p, a, m, and i for b = z^(i-1), z a generator of GF(p^a)^*, or 0 for b = 0
Read( "family2.g" );; SetPrintFormattingStatus( "*stdout*", false );;
for l in [ [ 5, 2, 3, 0 ], [ 5, 2, 3, 1 ], [ 5, 2, 3, 2 ], [ 5, 2, 4, 0 ], [ 5, 3, 3, 1 ], [ 5, 3, 3, 0 ], [ 5, 3, 4, 0 ], [ 7, 1, 5, 1 ], [ 7, 2, 3, 0 ], [ 7, 2, 4, 1 ], [ 7, 2, 4, 2 ], [ 7, 2, 5, 1 ], [ 7, 2, 5, 0 ],
           [ 7, 2, 6, 0 ], [ 7, 3, 4, 1 ], [ 7, 3, 5, 1 ], [ 11, 2, 6, 1 ], [ 11, 2, 7, 1 ], [ 11, 2, 8, 1 ], [ 11, 2, 9, 1 ] ] do
    p := l[1];; a := l[2];; m := l[3];; if l[4] = 0 then b := 0*Z( p^a );; else b := Z( p^a )^( l[4]-1 );; fi;
    r := FF2_Check( p, a, b, m );;
    Print( "p ", p, " q ", p^a, " m ", m, " b ", b, " |S|=q^(m+1) ", r.logorder = a*( m+1 ), " class m ", r.class = m, " rank ", r.rank, " |Z(S)|=q ", r.Z, " exponent p (200 random elements) ", r.exp,
           " E el.ab. of order q^2 ", r.Eelab, " C_S(E)=E ", r.CE, " N_S(E)=E<x_2> of order q^3 ", r.NE, " lambda in Aut(S) ", r.lambda, "\n" );
od;
QUIT;
