# Which group of the residual of the c3gen parent of S = Syl_3((PSU_3(8) x PSU_3(8))<sigma, t>) is S?  (13 Dec 2026.)
# As validation/c3gen/alt21/find_known4.g: the lines of INFILE (res9x_2187_<PID>.txt, the descendants S = Qs/U left
# over by tier 1, one per isomorphism class) are read one by one; for each group T with the invariants of S an
# isomorphism test (ANUPQ IsIsomorphicPGroup) decides.  The p9 index of line i is i plus the offset of the unit in
# units9s_manifest.txt.
#   run: gap -q -b -o 3g -l ";$(pwd)/../../gap" scripts/stage1a.g -c 'PORD := 2187; PID := <parent>;' \
#            validation/c3gen/stage9.g validation/r5c3_psu8/find_psu8.g
if not IsBound( INFILE ) then INFILE := FS39_Path( Concatenation( "validation/c3gen/res9x_2187_", String( PID ), ".txt" ) ); fi;
LoadPackage( "anupq", false );
Read( FS39_Path( "validation/r5c3_psu8/psu8_S.g" ) );
PS := PcGroupCode( PSU8_CODE, 3^9 );
PSinv := function( G )
    return [ RankPGroup( G ), PClassPGroup( G ), Size( Centre( G ) ), Size( DerivedSubgroup( G ) ), Exponent( G ),
             AbelianInvariants( G ), List( LowerCentralSeries( G ), Size ), List( PCentralSeries( G, 3 ), Size ),
             AbelianInvariants( Centre( G ) ), Collected( List( ConjugacyClasses( G ), Size ) ) ];
end;
PSi := PSinv( PS );
Print( "# PSU8 S: invariants ", PSi{[ 1 .. 9 ]}, "\n" );
PSlines := Filtered( SplitString( StringFile( INFILE ), "\n" ), l -> Length( l ) > 0 );
Print( "# ", INFILE, ": ", Length( PSlines ), " lines\n" );
PSfound := [];
for PSidx in [ 1 .. Length( PSlines ) ] do
    PSw := SplitString( PSlines[PSidx], " " );
    if PSw[1] <> "R" or Length( PSw[2] ) <> 2 * m then Error( "find_psu8.g: bad line ", PSidx ); fi;
    PSmat := List( [ 1 .. m ], i -> [ IntChar( PSw[2][2*i-1] ) - 48, IntChar( PSw[2][2*i] ) - 48 ] ) * one;
    PST := PcGroupCode( CodePcGroup( MakeS9( PSmat ) ), 3^9 );
    if PSinv( PST ) = PSi then
        PSiso := IsIsomorphicPGroup( PST, PS );
        Print( "# line ", PSidx, ": invariants of S; isomorphic: ", PSiso, "\n" );
        if PSiso then Add( PSfound, PSidx ); fi;
    fi;
od;
Print( "# lines isomorphic to S: ", PSfound, "\n" );
QUIT;
