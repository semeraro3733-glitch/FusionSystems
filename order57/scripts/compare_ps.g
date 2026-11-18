#############################################################################
##
##  compare_ps.g  The comparison with the fusion systems of Parker and
##                Semeraro (../order76/scripts/compare_ps.g) for the prime 5:
##                the function reading the signature of a system from its
##                description line is replaced by one which does not depend
##                on the prime.
##
##  usage: gap -l ";<repo>/gap" -c 'FS76_P := 5; FS76_N := 5; FS76_DIR := "<repo>/order57/validation/5_5";' \
##             compare_ps.g -c 'FS76_ComparePSSignatures( "<repo>/order76/validation/ps/All5to5.g", "PS_5to5" ); QUIT;'
##
if not IsBound( FS76_ORDER ) then Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../order57/scripts/common.g" ) ); fi;
Read( Concatenation( FS76_REPO, "/order76/scripts/compare_ps.g" ) );

FS76_SignatureOfLine := function( line )
    local out, ess, parts, x, e, nums, i, j, k, s, PP;
    PP := Concatenation( FS76_PName, "^" );
    # |Out_F(S)| = N (...); essentials: DESC [n S-class(es), N:E=i, Out_F(E) = ... of order m]; ...
    i := PositionSublist( line, "|Out_F(S)| = " ) + 13;
    j := i; while line[j] in "0123456789" do j := j + 1; od;
    out := Int( line{[ i .. j - 1 ]} );
    ess := [];
    k := PositionSublist( line, "essentials: " );
    s := line{[ k + 12 .. Length( line ) ]};
    k := PositionSublist( s, " {generators also stored" );
    if k <> fail then s := s{[ 1 .. k - 1 ]}; fi;
    for x in SplitString( s, ";" ) do
        # order of E from the description p^n...
        i := PositionSublist( x, PP );
        if i = fail then
            # an abelian group given by its invariants a x b x ...
            i := 1; while x[i] = ' ' do i := i + 1; od;
            j := Position( x, '[' );
            e := Product( List( SplitString( Filtered( x{[ i .. j - 2 ]}, c -> c <> ' ' ), "x" ), Int ) );
        else
            j := i + 2;
            if x[j] = '{' then
                # p^{1+2k}_+-: extraspecial of order p^(1+2k)
                k := j + 3; while x[k] in "0123456789" do k := k + 1; od;
                e := FS76_P^( 1 + Int( x{[ j + 3 .. k - 1 ]} ) );
            else
                k := j; while x[k] in "0123456789" do k := k + 1; od; e := FS76_P^Int( x{[ j .. k - 1 ]} );
            fi;
        fi;
        i := Position( x, '[' ) + 1; j := i; while x[j] in "0123456789" do j := j + 1; od;
        nums := [ e, Int( x{[ i .. j - 1 ]} ) ];
        i := PositionSublist( x, "N:E=" ) + 4; j := i; while x[j] in "0123456789" do j := j + 1; od;
        Add( nums, Int( x{[ i .. j - 1 ]} ) );
        i := PositionSublist( x, " of order " ) + 10; j := i; while j <= Length( x ) and x[j] in "0123456789" do j := j + 1; od;
        Add( nums, Int( x{[ i .. j - 1 ]} ) );
        # is E elementary abelian?  (its description is then p^n)
        s := NormalizedWhitespace( x{[ 1 .. Position( x, '[' ) - 1 ]} );
        Add( nums, Length( s ) > 2 and s{[ 1, 2 ]} = PP and ForAll( s{[ 3 .. Length( s ) ]}, c -> c in "0123456789" ) );
        Add( ess, nums );
    od;
    Sort( ess );
    return [ out, ess ];
end;

