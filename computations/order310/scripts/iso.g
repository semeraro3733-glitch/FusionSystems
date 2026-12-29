#############################################################################
##  iso.g   isomorphism classes among groups with equal invariants (../generators/isolift.g, ../generators/isosplit.g)
##
##  To be set before:  INFILE (lines <number>;<class>;<code of S>, the groups of a class one after the other;  K<n> instead of a number: a known group), OUT, NN ( |S| = 3^NN ), LIMIT (seconds for one pair),
##  MODD, RESD (only the classes with number mod MODD = RESD).
##  Output lines  I;<number>;<number of the first group of the class that is isomorphic to it, or the number itself>.   A second start continues an interrupted run.
##  "Isomorphic" is always proved by an isomorphism (checked on the generators, bijective).  "Not isomorphic", and a pair without an answer (time limit, orbit too long; the
##  line "UNDECIDED ..." in the log), only means that both groups are treated.
##
SetPrintFormattingStatus( "*stdout*", false );; SetInfoLevel( InfoWarning, 0 );; LoadPackage( "io", false );; LoadPackage( "autpgrp", false );; LoadPackage( "datastructures", false );;
Read( "../generators/isolift.g" );; Read( "../generators/isosplit.g" );;      # (the program is started in the directory of the scripts)
IS_Test := function( S, T )      # "yes", "no", or a string that says why there is no answer
    local r;
    r := IO_CallWithTimeoutList( rec( seconds := LIMIT ), function( S, T )
        local f; f := IsoLiftSplit( S, T ); if f = false then return "no"; elif IsString( f ) then return f; fi;
        f := GroupHomomorphismByImages( S, T, GeneratorsOfGroup( S ), List( GeneratorsOfGroup( S ), y -> ImagesRepresentative( f, y ) ) );      # (checks the relations)
        if f <> fail and Size( S ) = Size( T ) and IsInjective( f ) then return "yes"; else return "verifyfail"; fi; end, [ S, T ] );
    if r[1] = true then return r[2]; elif r[1] = false then return "time limit"; else return "error"; fi;
end;;
IS_Run := function()
    local l, o, x, S, done, reps, cl, r, a, t;
    l := List( Filtered( SplitString( StringFile( INFILE ), "\n" ), y -> Length( y ) > 0 ), y -> SplitString( y, ";" ) ); done := [];
    if IsExistingFile( OUT ) then done := List( Filtered( SplitString( StringFile( OUT ), "\n" ), y -> Length( y ) > 0 ), y -> SplitString( y, ";" ) ); fi;
    cl := ""; reps := [];
    for x in l do
        if Int( x[2] ) mod MODD <> RESD then continue; fi;
        if x[2] <> cl then cl := x[2]; reps := []; fi;
        S := PcGroupCode( Int( x[3] ), 3^NN );
        if x[1][1] = 'K' then Add( reps, [ x[1], S ] ); continue; fi;      # (a known group)
        a := First( done, y -> y[2] = x[1] ); t := Runtime();
        if a <> fail then a := a[3]; if a = x[1] then Add( reps, [ x[1], S ] ); fi; continue; fi;
        a := x[1];
        for r in reps do
            o := IS_Test( r[2], S ); if o = "yes" then a := r[1]; break; elif o <> "no" then Print( "UNDECIDED ", r[1], " ", x[1], ": ", o, "\n" ); fi;
        od;
        if a = x[1] then Add( reps, [ x[1], S ] ); fi;
        o := OutputTextFile( OUT, true ); SetPrintFormattingStatus( o, false ); PrintTo( o, "I;", x[1], ";", a, "\n" ); CloseStream( o );
    od;
end;;
IS_Run(); Print( "CHUNKEND\n" );
QUIT;
