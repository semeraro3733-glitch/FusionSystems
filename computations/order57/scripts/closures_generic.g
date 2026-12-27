#############################################################################
##
##  closures_generic.g   FS57_ClosuresInGroup( X, p, T ): the subgroups K of
##  the group X with T <= K = <T^K> and |K|_p = |T| = p, one for each class
##  under N_X(T) (T itself included), by adjoining conjugates of T one at a
##  time (see the lemma in closures5.g; this version makes no assumption on
##  the representation of X).
##
FS57_ClosuresInGroup := function( X, p, T )
    local NT, found, i, K, NK, r, g, Tg, J, sz, inv, old, y;
    NT := Normalizer( X, T );
    found := [ rec( K := T, inv := [ Size( T ) ] ) ];
    i := 1;
    while i <= Length( found ) do
        K := found[i].K;
        NK := Normalizer( NT, K );
        for r in DoubleCosetRepsAndSizes( X, NT, NK ) do
            g := r[1];
            Tg := T^g;
            if IsSubset( K, Tg ) then continue; fi;
            J := ClosureGroup( K, Tg );
            sz := Size( J );
            if FS_PPart( sz, p ) <> p then continue; fi;
            inv := [ sz, Size( Normalizer( J, T ) ), Size( Center( J ) ) ];
            old := false;
            for y in found do
                if y.inv = inv and ( y.K = J or RepresentativeAction( NT, y.K, J ) <> fail ) then old := true; break; fi;
            od;
            if not old then Add( found, rec( K := J, inv := inv ) ); fi;
        od;
        i := i + 1;
    od;
    return List( found, r -> r.K );
end;
