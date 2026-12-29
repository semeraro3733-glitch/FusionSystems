#############################################################################
##  autlim.g   V5_Aut( P ): AutomorphismGroupPGroup( P ) with a time limit for groups of rank >= 5 (computed in a forked copy of GAP,
##             package IO); returns the record rec( size, glAutos, agAutos ) or rec( deferred := true )
##
if LoadPackage( "io", false ) <> true then Error( "package IO is needed" ); fi;
if not IsBound( V5_AUTSECONDS ) then V5_AUTSECONDS := 10; fi;
if not IsBound( V5_AUTFORKRANK ) then V5_AUTFORKRANK := 5; fi;
V5_AutChild := function( P )
    local a, pc, f;
    a := AutomorphismGroupPGroup( P ); pc := Pcgs( P );
    f := l -> List( l, h -> List( pc, g -> ExponentsOfPcElement( pc, ImagesRepresentative( h, g ) ) ) );
    return [ a.size, f( a.glAutos ), f( a.agAutos ) ];
end;;
V5_AutStat := rec( direct := 0, forked := 0, deferred := 0, ms := 0 );;
V5_Aut := function( P )
    local r, pc, f, t;
    if IsBound( P!.v5aut ) then return P!.v5aut; fi;
    if RankPGroup( P ) < V5_AUTFORKRANK then V5_AutStat.direct := V5_AutStat.direct + 1; r := AutomorphismGroupPGroup( P ); P!.v5aut := r; return r; fi;
    t := NanosecondsSinceEpoch();
    r := IO_CallWithTimeoutList( rec( seconds := V5_AUTSECONDS ), V5_AutChild, [ P ] );
    V5_AutStat.ms := V5_AutStat.ms + QuoInt( NanosecondsSinceEpoch() - t, 10^6 );
    if r[1] <> true or Length( r ) < 2 then V5_AutStat.deferred := V5_AutStat.deferred + 1; r := rec( deferred := true ); P!.v5aut := r; return r; fi;
    V5_AutStat.forked := V5_AutStat.forked + 1;
    pc := Pcgs( P ); r := r[2];
    f := l -> List( l, function( im ) local h; h := GroupHomomorphismByImagesNC( P, P, AsList( pc ), List( im, e -> PcElementByExponentsNC( pc, e ) ) ); SetIsBijective( h, true ); return h; end );
    r := rec( size := r[1], glAutos := f( r[2] ), agAutos := f( r[3] ) ); P!.v5aut := r;
    return r;
end;;
