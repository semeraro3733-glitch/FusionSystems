# Which group of the residual of 2187#9107 is Syl_3(Alt(21)) = known.4?  (13 December 2026.)
# The tier-1 filter keeps S = Syl_3(Alt(21)) = (C3 wr C3)^2 x C3 (README.md here), so one line of
# res9x_2187_9107.txt (the descendants S = Qs/U left over, one per isomorphism class) is S, and the family p9 gets it
# as one of its groups.  Its fusion systems were computed on their own (`known.4`: validation/known4_a6 for the
# automizers of the elementary abelian subgroup of order 3^7, validation/known4_rev for Stage 2 with two workers:
# 72 systems), so that p9 index gets the Stage 2 result of known.4 instead of a second run of about 11 hours.
#   run: gap -q -b -o 3g -l ";$(pwd)/../../gap" scripts/stage1a.g -c 'PORD := 2187; PID := 9107;' \
#            validation/c3gen/stage9.g validation/c3gen/alt21/find_known4.g
# (stage9.g reads setup9.g: Qs, m, one, MakeS9, built as for the units.)  INFILE (default the residual of 2187#9107)
# is read line by line.  For each group T whose invariants are those of known.4, the direct factors decide: if
# DirectFactorsOfGroup(T) has three factors with IdGroup [3,1], [81,7], [81,7], then T = C3 x A x B with A, B
# isomorphic to C3 wr C3 = SmallGroup(81,7), so T is isomorphic to known.4 = (C3 wr C3)^2 x C3.  (The isomorphism test
# of ANUPQ, IsIsomorphicPGroup, took more than 5 minutes and 1.5 GB on known.4 against itself; it is used only if
# ANUPQISO is set to true.)  The p9 index of line i is i plus the offset of the unit in units9s_manifest.txt.
if not IsBound( INFILE ) then INFILE := FS39_Path( "validation/c3gen/res9x_2187_9107.txt" ); fi;
if not IsBound( ANUPQISO ) then ANUPQISO := false; fi;
LoadPackage( "anupq", false );
K4 := Image( IsomorphismPcGroup( SylowSubgroup( AlternatingGroup( 21 ), 3 ) ) );
FS39_K4Id := function( F )
    if IdGroupsAvailable( Size( F ) ) then return IdGroup( F ); fi;
    return [ Size( F ), 0 ];
end;
K4factors := function( G )
    local df;
    # IdGroup only where the library has it (a factor of order 6561 or more has no id; such a T is not known.4)
    df := List( DirectFactorsOfGroup( G ), F -> FS39_K4Id( F ) );
    Sort( df );
    return df;
end;
Print( "# known.4: direct factors ", K4factors( K4 ), "\n" );
K4inv := function( G )
    return [ RankPGroup( G ), PClassPGroup( G ), Size( Centre( G ) ), Size( DerivedSubgroup( G ) ), Exponent( G ),
             AbelianInvariants( G ), List( LowerCentralSeries( G ), Size ), List( PCentralSeries( G, 3 ), Size ),
             AbelianInvariants( Centre( G ) ), Collected( List( ConjugacyClasses( G ), Size ) ) ];
end;
K4i := K4inv( K4 );
Print( "# known.4: order ", Size( K4 ), ", invariants ", K4i{[ 1 .. 9 ]}, "\n" );
K4lines := Filtered( SplitString( StringFile( INFILE ), "\n" ), l -> Length( l ) > 0 );
Print( "# ", INFILE, ": ", Length( K4lines ), " lines\n" );
K4found := [];
for K4idx in [ 1 .. Length( K4lines ) ] do
    K4w := SplitString( K4lines[K4idx], " " );
    if K4w[1] <> "R" or Length( K4w[2] ) <> 2 * m then Error( "find_known4.g: bad line ", K4idx ); fi;
    K4P := List( [ 1 .. m ], i -> [ IntChar( K4w[2][2*i-1] ) - 48, IntChar( K4w[2][2*i] ) - 48 ] ) * one;
    K4S := PcGroupCode( CodePcGroup( MakeS9( K4P ) ), 3^9 );
    if K4inv( K4S ) = K4i then
        K4df := K4factors( K4S );
        K4iso := K4df = [ [ 3, 1 ], [ 81, 7 ], [ 81, 7 ] ];
        Print( "# line ", K4idx, ": invariants of known.4; direct factors ", K4df, "; isomorphic to known.4: ", K4iso, "\n" );
        if ANUPQISO then Print( "#   IsIsomorphicPGroup: ", IsIsomorphicPGroup( K4S, K4 ), "\n" ); fi;
        if K4iso then Add( K4found, K4idx ); fi;
    fi;
od;
Print( "# lines isomorphic to known.4: ", K4found, "\n" );
QUIT;
