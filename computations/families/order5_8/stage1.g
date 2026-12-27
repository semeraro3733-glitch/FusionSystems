# Stages 1a and 1b of the pipeline ../../order57 on the groups S_b of order 5^8.
# usage: gap -q -b -o 3g -l ";../../../gap" -c 'BB := "w";' stage1.g < /dev/null     (BB = "0", "1" or "w")
FS76_P := 5; FS76_N := 8;
if not IsBound( BB ) then BB := "w"; fi;
LOGF := Concatenation( "logs/stage1_b", BB, ".log" ); PrintTo( LOGF, "" );
PLog := function( arg ) CallFuncList( AppendTo, Concatenation( [ LOGF ], arg ) ); end;
LoadPackage( "FusionSystems", false );
Read( "lib.g" );
REPO := Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/" );
FS76_DIR := Concatenation( REPO, "families/order5_8" );
Read( Concatenation( REPO, "order57/scripts/common.g" ) );
Read( Concatenation( REPO, "order57/scripts/stage1a.g" ) );
Read( Concatenation( REPO, "order57/scripts/stage1b.g" ) );
SetInfoLevel( InfoFusionSystems, 1 );
b := rec( 0 := Zero( F25 ), 1 := One( F25 ), w := w0 ).( BB );
S := mk( b );
t := Runtime();
r := FS76_Cheap( S );
PLog( "S_", BB, ": Stage 1a ", r.status, " (", Runtime() - t, " ms)\n" );
if r.status = "survive" then
  PLog( "invariants ", r.inv, "\n" );
  for c in r.cands do PLog( "  |E| = 5^", LogInt( c.order, 5 ), ", |N_S(E):E| = ", c.index, " ", c.type, ", el.ab. ", c.elab, ", rank ", c.rank, ", |Aut(E)| = ", c.autorder,
     ", |Z(E)| = ", Size( Center( c.E ) ), ", normal ", IsNormal( S, c.E ), "\n" ); od;
else PLog( r.reason, "\n" ); fi;
t := Runtime();
r := FS76_Stage1b( S );
PLog( "S_", BB, ": Stage 1b ", r.status, " (", Runtime() - t, " ms), |Aut(S)| = ", r.autorder, "\n" );
if IsBound( r.reason ) then PLog( r.reason, "\n" ); fi;
for c in r.proto do PLog( "  proto-essential: ", c, "\n" ); od;
QUIT;
