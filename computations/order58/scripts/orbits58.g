#############################################################################
##
##  orbits58.g    The orbits of H = N_Aut(P)(<al>) on the admissible al-invariant subspaces Y <= M^* (see gen58.g), computed by ../c/orb58.c.
##
##  G58_ORB := path of the compiled program orb58.
##
if not IsBound( G58_ORB ) then G58_ORB := "../c/orb58"; fi;
G58_TMP := DirectoryTemporary();;

# types [ i_1, .., i_r ] for the components of D, sum s, multiples of f_j, at most dimN_j; cond( type ) selects.  Result: rec( type, number of admissible Y )
G58_AllTypes := function( D, s, cond )
  local res, rec1;
  res := [];
  rec1 := function( j, left, typ, num ) local c, i, q;
    if j > Length( D.comps ) then if left = 0 and num > 0 and cond( typ ) then Add( res, rec( type := typ, number := num ) ); fi; return; fi;
    c := D.comps[j]; q := 5^c.f;
    for i in [ 0 .. QuoInt( Minimum( left, c.dimN ), c.f ) ] do rec1( j+1, left-i*c.f, Concatenation( typ, [ i*c.f ] ), num*G58_Gbin( c.dimN/c.f, i, q )*q^( i*( c.dim-c.dimN )/c.f ) ); od; end;
  rec1( 1, s, [], 1 ); return res;
end;;

# write the input of orb58 for the types ty; the result is the list of rec( type, size, Y ) with Y an s x m matrix over GF(5) (rows = elements of M^*)
G58_Orbits := function( R, D, ty )
  local B, Bi, gens, r, pos, pi, blocks, g, h, j, k, v, out, fin, fou, str, line, res, sp, rows, x, w, wr, i, num, l, ims, a;
  if ty = [] then return []; fi;
  B := Concatenation( List( D.comps, c -> c.basis ) ); ConvertToMatrixRep( B, 5 ); Bi := B^-1; r := Length( D.comps );
  pos := []; k := 0; for j in [ 1 .. r ] do pos[j] := [ k+1 .. k+D.comps[j].dim ]; k := k+D.comps[j].dim; od;
  gens := Filtered( Set( D.gens, g -> B*g*Bi ), g -> g <> g^0 );
  fin := Filename( G58_TMP, "in.txt" ); fou := Filename( G58_TMP, "out.txt" );
  out := OutputTextFile( fin, false ); SetPrintFormattingStatus( out, false );
  wr := function( m ) local x, y; for x in m do for y in x do AppendTo( out, IntFFE( y ), " " ); od; AppendTo( out, "\n" ); od; end;
  AppendTo( out, r, " ", R.s, " ", Length( gens ), " ", Length( ty ), " ", R.n, "\n" );
  for j in [ 1 .. r ] do AppendTo( out, D.comps[j].dim, " ", D.comps[j].f, "\n" );
    if D.comps[j].f > 1 then wr( (B*D.A*Bi){pos[j]}{pos[j]} ); fi; wr( D.comps[j].basis*TransposedMat( R.Nm ) ); od;
  for g in gens do ims := [];
    for j in [ 1 .. r ] do k := Filtered( [ 1 .. r ], k -> not IsZero( g{pos[j]}{pos[k]} ) ); if Length( k ) <> 1 then Error( "the components are not permuted" ); fi; Add( ims, k[1] ); od;
    if Set( ims ) <> [ 1 .. r ] then Error( "no permutation" ); fi;
    for j in ims do AppendTo( out, j-1, " " ); od; AppendTo( out, "\n" );
    for j in [ 1 .. r ] do wr( g{pos[j]}{pos[ims[j]]} ); od; od;
  for x in ty do for i in x.type do AppendTo( out, i, " " ); od; AppendTo( out, "\n" ); od;
  CloseStream( out );
  x := Process( DirectoryCurrent(), Filename( DirectoriesSystemPrograms(), "sh" ), InputTextNone(), OutputTextNone(), [ "-c", Concatenation( G58_ORB, " < ", fin, " > ", fou, " 2>&1" ) ] );
  if x <> 0 then Error( "orb58 failed: ", StringFile( fou ) ); fi;
  res := []; num := fail;
  for line in SplitString( StringFile( fou ), "\n" ) do
    if line = "" then continue; fi;
    sp := SplitString( line, " " );
    if line[1] = '#' then num := Int( sp[5] ); continue; fi;
    rows := []; w := SplitString( sp[3], ";" ); while Length( w ) < r do Add( w, "" ); od;
    for j in [ 1 .. r ] do for l in Filtered( SplitString( w[j], "," ), z -> z <> "" ) do v := ListWithIdenticalEntries( R.m, 0*o5 ); for a in [ 1 .. Length( l ) ] do v[ pos[j][a] ] := ( INT_CHAR( l[a] )-48 )*o5; od; Add( rows, v ); od; od;
    if Length( rows ) <> R.s then Error( "number of rows" ); fi;
    Add( res, rec( type := ty[ Int( sp[1] )+1 ].type, size := Int( sp[2] ), Y := rows*B ) );
  od;
  if num <> Sum( ty, x -> x.number ) or num <> Sum( res, x -> x.size ) then Error( "number of the subspaces: ", num, " instead of ", Sum( ty, x -> x.number ) ); fi;
  return res;
end;;

# the group S = P^*/Y^0, given by the generators of U
G58_GroupOfY := function( R, Y )
  local U, u, S;
  u := NullspaceMat( TransposedMat( Y ) );
  U := SubgroupNC( R.C, List( u, v -> Product( [ 1 .. R.m ], j -> R.mg[j]^IntFFE( v[j] ) ) ) );
  S := R.C/U; return S;
end;;
