# cmp_auts2_6984357.g (helper B, 26 Dec 2026; cmp_auts_6984357.g with lines not broken and a summary line per Borel subgroup): r4c4.6984357, Borel subgroups 52, 57 and 67.  For every essential subgroup E
# whose auts list (generators of the stored Aut_F(E)) differs between the recorded checkpoint (fsw6b
# logs/stage2_r4c4.6984357_ckpt.txt, a586dfb335773314) and the union of the parts z0-z3 (S/derived/r4c4.6984357_union_ckpt.txt,
# df16324d8b7acae6): whether the two lists generate the same subgroup of Aut(E), with the orders.  The D: records are read as
# FS39_SystemFromData (scripts/stage2.g) reads them (exponent vectors with respect to Pcgs(S), S := PcGroupCode( code, 3^9 )
# as in run_part.g), but with GroupHomomorphismByImages (checked) instead of GroupHomomorphismByImagesNC.
SizeScreen( [ 4096, 100 ] );
CMP_CODE := 307236173374053286183455568607467609081751746645191703318;
CMP_S := PcGroupCode( CMP_CODE, 3^9 );
CMP_PCGS := Pcgs( CMP_S );
CMP_EL := v -> PcElementByExponentsNC( CMP_PCGS, v );

CMP_Read := function( path )
    local res, cur, l, w;
    res := rec( );
    cur := fail;
    for l in SplitString( StringFile( path ), "\n" ) do
        if StartsWith( l, "B " ) then
            w := SplitString( l, " " );
            cur := w[2];
            res.(cur) := [ ];
        elif StartsWith( l, "D: " ) then
            Add( res.(cur), EvalString( l{[ 4 .. Length( l ) ]} ) );
        fi;
    od;
    return res;
end;

CMP_Run := function( )
    local A, B, T, U, b, da, db, s, e, ea, eb, gens, E, ha, hb, Ga, Gb, same;
    A := CMP_Read( "/home/user/fsw6b/order39/logs/stage2_r4c4.6984357_ckpt.txt" );
    B := CMP_Read( "/tmp/claude-0/s/489159596238/scratchpad/derived/r4c4.6984357_union_ckpt.txt" );
    T := rec( systems := 0, autSdiffer := 0, essentials := 0, gensdiffer := 0, identical := 0, pairs := 0,
              notauts := 0, samegroup := 0, othergroup := 0 );
    for b in [ "52", "57", "67" ] do
        U := rec( systems := 0, essentials := 0, identical := 0, pairs := 0, samegroup := 0, othergroup := 0, notauts := 0,
                  orders := [ ] );
        da := A.(b);
        db := B.(b);
        if Length( da ) <> Length( db ) then Error( "different numbers of systems in Borel ", b ); fi;
        for s in [ 1 .. Length( da ) ] do
            T.systems := T.systems + 1;
            U.systems := U.systems + 1;
            if da[s].autS <> db[s].autS then T.autSdiffer := T.autSdiffer + 1; fi;
            if Length( da[s].ess ) <> Length( db[s].ess ) then
                Error( "different numbers of essentials in Borel ", b, ", system ", s );
            fi;
            for e in [ 1 .. Length( da[s].ess ) ] do
                T.essentials := T.essentials + 1;
                U.essentials := U.essentials + 1;
                ea := da[s].ess[e];
                eb := db[s].ess[e];
                if ea.gens <> eb.gens then
                    T.gensdiffer := T.gensdiffer + 1;
                    Print( "#CMP Borel ", b, " system ", s, " essential ", e, ": gens differ\n" );
                elif ea.auts = eb.auts then
                    T.identical := T.identical + 1;
                    U.identical := U.identical + 1;
                else
                    T.pairs := T.pairs + 1;
                    U.pairs := U.pairs + 1;
                    gens := List( ea.gens, CMP_EL );
                    E := SubgroupNC( CMP_S, gens );
                    ha := List( ea.auts, imgs -> GroupHomomorphismByImages( E, E, gens, List( imgs, CMP_EL ) ) );
                    hb := List( eb.auts, imgs -> GroupHomomorphismByImages( E, E, gens, List( imgs, CMP_EL ) ) );
                    if Length( ha ) = 0 or Length( hb ) = 0 or ForAny( Concatenation( ha, hb ), h -> h = fail )
                       or not ForAll( Concatenation( ha, hb ), IsBijective ) then
                        T.notauts := T.notauts + 1;
                        U.notauts := U.notauts + 1;
                        Print( "#CMP Borel ", b, " system ", s, " essential ", e, ": not all automorphisms of E\n" );
                    else
                        Ga := Group( ha );
                        Gb := Group( hb );
                        same := Size( Ga ) = Size( Gb ) and ForAll( hb, h -> h in Ga );
                        if same then T.samegroup := T.samegroup + 1; else T.othergroup := T.othergroup + 1; fi;
                        if same then U.samegroup := U.samegroup + 1; else U.othergroup := U.othergroup + 1; fi;
                        Add( U.orders, [ Size( E ), Size( Ga ), Size( Gb ) ] );
                        Print( "#CMP Borel ", b, " system ", s, " essential ", e, ": |E| = ", Size( E ), ", ",
                               Length( ha ), " and ", Length( hb ), " generators, orders ", Size( Ga ), " and ",
                               Size( Gb ), ", the same subgroup of Aut(E): ", same, "\n" );
                    fi;
                fi;
            od;
        od;
        Print( "#CMP Borel ", b, ": ", U.systems, " systems, ", U.essentials, " essentials, ", U.identical,
               " with identical auts lists, ", U.pairs, " pairs with different lists, ", U.samegroup,
               " of them the same subgroup of Aut(E), ", U.othergroup, " not, ", U.notauts,
               " with a list that is not of automorphisms; [ |E|, orders of the two subgroups ] of the pairs with their numbers: ",
               Collected( U.orders ), "\n" );
    od;
    Print( "#CMP total: ", T, "\n" );
end;

CMP_Run( );
QUIT;
