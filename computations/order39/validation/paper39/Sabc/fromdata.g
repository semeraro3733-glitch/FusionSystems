FS39_SystemFromData := function( S, d )
    local pcgsS, el, autS, ess, auts, e, E, gens;
    pcgsS := Pcgs( S );
    el := v -> PcElementByExponentsNC( pcgsS, v );
    autS := List( d.autS, imgs -> GroupHomomorphismByImagesNC( S, S, AsList( pcgsS ), List( imgs, el ) ) );
    ess := []; auts := [];
    for e in d.ess do
        gens := List( e.gens, el );
        E := SubgroupNC( S, gens );
        Add( ess, E );
        Add( auts, List( e.auts, imgs -> GroupHomomorphismByImagesNC( E, E, gens, List( imgs, el ) ) ) );
    od;
    return FusionSystem( S, autS, ess, auts );
end;
