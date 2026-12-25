# e7hook.g (25 December 2026): the automizer candidates of the elementary abelian class E = 3^7 of p9.131054 from
# scripts/e7gen.g (validation/p9_131054_e7/notes.md), read from the cache validation/p9_131054_e7/cands_cache.g, so
# that every part and the final run use the same candidates (and so the same random state after the setup).  The
# runs of 25 December before 16:10 UTC (parts w1-w3 and helper C's Borel subgroups 1-38) had no candidates for E (the
# package stops at |GL_7(3)|) and are not used.  Read after validation/borel_split/run_part.g (launch_e.sh).
Read( FS39_Path( "scripts/e7gen.g" ) );
if not IsBound( FS38_A6ExtraRows ) or not IsBound( FS38_A6ExtraRows[6] ) then Error( "e7hook: the GL_6(3) table without the A6 correction" ); fi;
FS39_USE_E7GEN := true;
FS39_E7GEN_CACHE := FS39_Path( "validation/p9_131054_e7/cands_cache.g" );
if not IsReadableFile( FS39_E7GEN_CACHE ) then Error( "e7hook: the cache ", FS39_E7GEN_CACHE, " is missing" ); fi;
if not IsBound( FS39_Stage2CandidatesE7Base ) then
    FS39_Stage2CandidatesE7Base := FS39_Stage2Candidates;
    FS39_Stage2Candidates := function( S, P )
        local r;
        r := FS39_E7GenCandidates( S, P );
        if r <> fail then return r; fi;
        return FS39_Stage2CandidatesE7Base( S, P );
    end;
fi;
