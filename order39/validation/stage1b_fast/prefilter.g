# test copy (7 December 2026): FS39_PreFilter1b of scripts/stage1b.g, extended to groups of p-class > 2:
# the filters of Stage 2 that need no Aut(S) (scripts/pattern32.g, scripts/e34.g, each followed by
# the rules (R3a), (R3), (R3')) before Stage 1b, when e34.g is loaded (FS39_E34Filter bound, as in
# scripts/stage1b2_batch.g, which reads stage2.g).  The filters run on a copy of the record of
# Stage 1a with new subgroup objects for the candidates, so Stage 1b sees the objects of Stage 1a
# without attributes computed by the filters.
if not IsBound( FS39_PREFILTER_E34 ) then FS39_PREFILTER_E34 := true; fi;
FS39_PreFilter1b := function( S )
    local r, f, filt, filts;
    if PClassPGroup( S ) = 2 then
        filts := [ FS39_Pattern32Filter, FS39_PClass2Filter ];
    elif FS39_PREFILTER_E34 = true and IsBound( FS39_E34Filter ) and IsBound( FS39_USE_E34 ) and FS39_USE_E34 = true then
        filts := [ FS39_Pattern32Filter, FS39_E34Filter ];
    else
        return fail;
    fi;
    r := FS38_Cheap( S );
    if r.status <> "survive" then return Concatenation( "Stage 1a: ", r.reason ); fi;
    if PClassPGroup( S ) <> 2 then
        r := rec( status := r.status, inv := r.inv, cands := List( r.cands, function( c )
                 local d;
                 d := ShallowCopy( c );
                 d.E := SubgroupNC( S, GeneratorsOfGroup( c.E ) );
                 return d;
             end ) );
    fi;
    for filt in filts do
        f := filt( S, r );
        if f <> fail then
            if f.status = "reject" then return f.log; fi;
            r := f.cheap;
        fi;
    od;
    return fail;
end;
