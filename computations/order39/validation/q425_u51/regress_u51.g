# Control of Lemma U51 (validation/q425_u51/notes.md, 13 December 2026): on every group of order 3^9 with stored systems
# (data/systems), the essential subgroups of the stored systems which are abelian of order 3^6 and not normal in S are
# run through U51_Check (the hypotheses of the lemma and the condition on X and P).  None of them may be excluded
# (ok = true); the Stage 1a candidates of the same kind are counted too.
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
Read( FS_Repo( "order39/validation/q425_u51/u51.g" ) );
SetPrintFormattingStatus( "*stdout*", false );
L := [
[ "r2c8.3", 59495143631109732420191909427774566669542327833709658968065867646 ],
[ "r3c5.39817", 1170923915758537894759335648479410202059849192015256542663491663591168 ],
[ "r3c5.61011", 1340262257028439286334012431227328878290202278332515363402403222492706405566232866809584316210640642 ],
[ "r3c5.115488", 7802030390538360564214224574622300538858835198113103 ],
[ "r4c5.23618", 6045486456788514310610563967027134808731250740000999916858194 ],
[ "r4c5.23620", 6045486456788514310610563967027134808731250740018592102902610 ],
[ "r4c5.23622", 6045486456788514310610563967027134808731250740036184288947026 ],
[ "r4c5.23638", 118993309928180482235313307562496738361194636074345094070221040466 ],
[ "r4c5.23640", 118993309928180482235313307562496738361194636074345111662407084882 ],
[ "r4c4.6980491", 15609214722047111018821092750468303057778435004971794 ],
[ "r4c4.6981759", 307236173374053286183455568607467609080712945651454982934 ],
[ "r4c4.6984357", 307236173374053286183455568607467609081751746645191703318 ],
[ "r3c4.116444", 26786983954486368319606936568217225296624744899284110052760252910017800918311780121 ],
[ "r3c4.124374", 26786984046675549817127557133730070943631723090530747057866296000047078268601253657 ],
[ "r6c3.52310", 5282461163869979421416446108416 ],
[ "known.1", 2680320250790666611749545326315553452331464556900593115186794432941718258713497374948116304601379584 ],
[ "known.2", 51098906441460295411706854096431038764516419077724344360162587498691660137907094807343183707593618063917003509510 ],
[ "known.3", 1981659270494882747045198593995360383660639263744 ],
[ "known.4", 259903703777976785330044350025367552 ],
[ "known.5", 259877299921675496885916698948077056 ],
[ "known.6", 13649870709307318731008 ] ];
bad := 0;
U51_Kind := E -> Size( E ) = 3^6 and IsAbelian( E );
for x in L do
    S := PcGroupCode( x[2], 3^9 );
    cheap := FS38_Cheap( S );
    na := [ 0, 0, 0 ];
    if cheap.status = "survive" then
        cs := List( cheap.cands, c -> SubgroupNC( S, GeneratorsOfGroup( c.E ) ) );
        cs := Filtered( cs, E -> U51_Kind( E ) and not IsNormal( S, E ) );
        ta := List( cs, E -> U51_Check( S, E ) );
        na := [ Length( cheap.cands ), Length( cs ), Number( ta, r -> r.ok ) ];
    fi;
    Read( FS39_Path( "data/systems/", x[1], ".g" ) );
    ess := [];
    for r in FS39_SYSTEMS do
        F := FS39_SystemFromData( S, r.data );
        Append( ess, EssentialSubgroups( F ) );
    od;
    es := Filtered( ess, E -> U51_Kind( E ) and not IsNormal( S, E ) );
    tb := List( es, E -> U51_Check( S, E ) );
    hyp := Number( tb, r -> IsBound( r.sizeX ) );
    nb := [ Length( FS39_SYSTEMS ), Length( ess ), Length( es ), hyp, Number( tb, r -> r.ok ) ];
    bad := bad + nb[5];
    Print( "# ", x[1], ": Stage 1a candidates [all, abelian 3^6 not normal, excluded] ", na,
           "; stored systems [systems, essential subgroups, abelian 3^6 not normal, hypotheses, excluded] ", nb, "\n" );
    for r in Filtered( tb, r -> IsBound( r.sizeX ) ) do Print( "#   ", r.log, "\n" ); od;
od;
Print( "# done: ", bad, " essential subgroups excluded (must be 0)\n" );
QUIT;
