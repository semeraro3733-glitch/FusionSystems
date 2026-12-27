# per shape (|E|, d(E), type): the time of AutomorphismGroupPGroup (+ radical test) and of the
# staged extra test (scripts/radical_chains.g), and how often it rejects
Read( FS39_AUTCANDS_FUNCS );
out := FS39_PROF_OUT8; PrintTo( out, "" );
for p in FS39_PROF_PICKS do
    x := GRPS39_CLASS_MATRIX[ p[4] ][ p[5] ][ p[2] ];
    desc := FS39_ParentDescendants( x );
    n := Minimum( p[3], Length( desc ) );
    st := rec();
    for i in [ 1 .. n ] do
        for r in FS39_CollectAutCands( desc[i] ) do
            key := Concatenation( String( Size( r.E ) ), "_", String( RankPGroup( r.E ) ), "_", r.type );
            if not IsBound( st.( key ) ) then st.( key ) := rec( n := 0, taut := 0, ttest := 0, caught := 0, radical := 0 ); fi;
            s := st.( key ); s.n := s.n + 1;
            t := Runtime(); o := FS39_AutOutcome( r ); s.taut := s.taut + Runtime() - t;
            if o = "radical" then s.radical := s.radical + 1; fi;
            t := Runtime(); c := FS38_ExtraRadicalTest( r.N, r.E, r.chars ); s.ttest := s.ttest + Runtime() - t;
            if c then s.caught := s.caught + 1; fi;
        od;
    od;
    AppendTo( out, p[6], ": ", n, " groups\n" );
    for key in RecNames( st ) do
        s := st.( key );
        AppendTo( out, "   ", key, ": ", s.n, " candidates, Aut+radical ", Int( s.taut / s.n ), " ms each, extra test ", Int( s.ttest / s.n ), " ms each, caught ", s.caught, ", radical rejections ", s.radical, "\n" );
    od;
od;
QUIT;
