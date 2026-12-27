# For every t-closure K of an element t of order 3 in GL(d,3), d = 2..5 (the tables CC_ClosuresGL, cached), and every
# normal 3'-subgroup N of K: is the stabiliser St of tN in Aut(K/N) abelian?  (If so for d <= 4, the double cosets
# A2 g A1 and A1 g A2 of FS39_FlagProductClosures coincide, as Q1 = K1/N1 is isomorphic to Q2 = K2/N2 by an isomorphism
# mapping t1 N1 to t2 N2, and one of the two blocks has dimension at most 3 since d1 + d2 <= 7.)  30 November 2026.
#   gap -q -b -o 6g order39/validation/flag_closures/product_fix/stab_check.g 2>&1 | grep "^OUT "
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
SizeScreen( [ 4096, 24 ] );
FS39_DIR := FS_Repo( "order39" );
Read( FS_Repo( "order39/scripts/stage2.g" ) );
F := GF( 3 );
jordan := function( parts )
    local d, m, s, p, i;
    d := Sum( parts ); m := MutableCopyMat( IdentityMat( d, F ) ); s := 0;
    for p in parts do for i in [ 1 .. p - 1 ] do m[ s + i ][ s + i + 1 ] := One( F ); od; s := s + p; od;
    return ImmutableMatrix( F, m );
end;
types := rec( d2 := [ [ 2 ] ], d3 := [ [ 2, 1 ], [ 3 ] ], d4 := [ [ 2, 1, 1 ], [ 2, 2 ], [ 3, 1 ] ],
              d5 := [ [ 2, 1, 1, 1 ], [ 2, 2, 1 ], [ 3, 1, 1 ], [ 3, 2 ] ] );
nonab := [];
for d in [ 2 .. 5 ] do
    for parts in types.( Concatenation( "d", String( d ) ) ) do
        t := jordan( parts );
        L := CC_ClosuresGL( d, 3, t );
        Print( "OUT d = ", d, ", Jordan type ", parts, ": ", Length( L ), " closures of orders " );
        Ks := List( L, gs -> Group( Concatenation( [ t ], gs ), IdentityMat( d, F ) ) );
        Print( List( Ks, Size ), "\n" );
        for K in Ks do
            if not t in K then Error( "t not in K" ); fi;
            for N in Filtered( NormalSubgroups( K ), N -> Size( N ) mod 3 <> 0 ) do
                nat := NaturalHomomorphismByNormalSubgroup( K, N );
                Q := Image( nat ); tb := ImageElm( nat, t );
                A := AutomorphismGroup( Q );
                St := Stabilizer( A, tb );
                if not IsAbelian( St ) then
                    Add( nonab, [ d, parts, Size( K ), Size( N ), Size( St ) ] );
                    Print( "OUT   NON-ABELIAN St: |K| = ", Size( K ), ", |N| = ", Size( N ), ", |Q| = ", Size( Q ), ", |St| = ", Size( St ), " (", StructureDescription( Q ), "; St ", StructureDescription( St ), ")\n" );
                fi;
            od;
        od;
    od;
od;
Print( "OUT non-abelian cases: ", Length( nonab ), "\n" );
QUIT;
