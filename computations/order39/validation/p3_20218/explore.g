# explore.g (14 December 2026): the group p3.20218 (family p3, parent 6561#1379028; Stage 2 (queue w1, validation/p3_stage2) found
# a system at about 20:34 UTC): centre, class, exponent, rank, direct factors (with IdGroup up to order 3^7), the
# characteristic series sizes.  Code from data/stage1a/p3/u2111_codes.txt (line 20218;6561;1379028;age;code).
#   run (in order39): gap -q -b -o 2g validation/p3_20218/explore.g > validation/p3_20218/explore.out
SetPrintFormattingStatus( "*stdout*", false );
w := SplitString( First( Filtered( SplitString( StringFile( "data/stage1a/p3/u2111_codes.txt" ), "\n" ), l -> l <> "" ),
       l -> StartsWith( l, "20218;" ) ), ";" );
if w[2] <> "6561" or w[3] <> "1379028" then Error( "code line" ); fi;
S := PcGroupCode( Int( w[5] ), 3^9 );
Print( "#D p3.20218: |S| = ", Size( S ), ", |Z(S)| = ", Size( Centre( S ) ), ", class ", NilpotencyClassOfGroup( S ),
       ", exponent ", Exponent( S ), ", d(S) = ", Length( MinimalGeneratingSet( S ) ), ", |S'| = ", Size( DerivedSubgroup( S ) ),
       ", |Phi(S)| = ", Size( FrattiniSubgroup( S ) ), "\n" );
Print( "#D abelian invariants ", AbelianInvariants( S ), ", Z(S) invariants ", AbelianInvariants( Centre( S ) ), "\n" );
df := DirectFactorsOfGroup( S );
Print( "#D direct factors: ", List( df, function( U ) if Size( U ) <= 3^7 then return IdGroup( U ); else return [ Size( U ) ]; fi; end ), "\n" );
Print( "#D lower central series sizes ", List( LowerCentralSeries( S ), Size ), ", upper ", List( UpperCentralSeries( S ), Size ), "\n" );
Print( "#D parent check: IdGroup(S/P_2(S)) via size ", Size( S / PCentralSeries( S, 3 )[3] ), "\n" );
QUIT;
