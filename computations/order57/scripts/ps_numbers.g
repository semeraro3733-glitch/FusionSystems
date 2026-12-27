#############################################################################
##
##  ps_numbers.g   The position, in the reference lists of Parker and
##                 Semeraro (../order76/validation/ps/All5to3.g, All5to4.g,
##                 in the order of their data files), of each fusion system
##                 returned by AllFusionSystems for SmallGroup(125,3) and
##                 SmallGroup(625,7) (the systems A_i, B_i of
##                 logs/products_<id>.log).
##  usage (in order57/): gap -q -o 2g scripts/ps_numbers.g > logs/ps_numbers.txt
##
Read( "scripts/common.g" );
Read( Concatenation( FS76_REPO, "/order76/scripts/ps_reference.g" ) );
Read( Concatenation( FS76_REPO, "/order76/scripts/compare_ps.g" ) );
# the signature [ |Out_F(S)|, sorted [ |E|, |Out_F(E)| ] ] of a system of the package
FS57_Sig2 := function( F )
    local l, c, E, hE, AE;
    l := [];
    for c in FS_GenuineEssentialClasses( F ) do
        E := F!.nodes[ c[1] ].rep;
        hE := FS_AutHandle( E );
        AE := FS_AutSubgroup( hE, Concatenation( FS_AutSGenerators( F, E ), FS_AutFGenerators( F, E ) ) );
        Add( l, [ Size( E ), Size( AE ) / Size( FS_AutSubgroup( hE, FS_InnerAutGenerators( E ) ) ) ] );
    od;
    Sort( l );
    return [ Size( FS_ComplementData( F ).model ), l ];
end;
for c in [ [ "All5to3.g", "PS_5to3", [ 125, 3 ] ], [ "All5to4.g", "PS_5to4", [ 625, 7 ] ] ] do
  Read( Concatenation( FS76_REPO, "/order76/validation/ps/", c[1] ) );
  L := ValueGlobal( c[2] );
  # (FS76_PSSystem fails for some records, see ps_reference.g: comparison by signatures, and by isomorphism for 5^3)
  if c[3] = [ 125, 3 ] then P := List( L, FS76_PSSystem ); else P := List( L, r -> fail ); fi;
  G := List( L, function( r ) local x; x := CALL_WITH_CATCH( FS76_PSSignature, [ r ] ); if x[1] then return x[2]; fi; return rec( sig := fail ); end );
  M := AllFusionSystems( SmallGroup( c[3] ) );
  Print( c[2], ": ", Length( L ), " reference systems, ", Length( M ), " systems on SmallGroup", c[3], "\n" );
  for i in [ 1 .. Length( M ) ] do
    m := Filtered( [ 1 .. Length( P ) ], k -> P[k] <> fail and IdGroup( UnderlyingGroup( P[k] ) ) = c[3] and IsIsomorphicFusionSystems( P[k], M[i] ) );
    sg := FS57_Sig2( M[i] );
    Print( "  ", i, " ", sg, " -> reference by isomorphism ", m, ", by signature ", Filtered( [ 1 .. Length( G ) ], k -> G[k].sig = sg ), "\n" );
  od;
od;
QUIT;
