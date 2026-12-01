#############################################################################
##
##  unit1a.g   Generation and Stage 1a for one unit of a large family
##             (scripts/units.py, scripts/run_units.sh).
##
##  FS39_RunUnit( r, c, segs, outfile, codesfile ): for each segment
##  [ k, a, b ] the descendants number a..b of the k-th parent of the family
##  (GRPS39_CLASS_MATRIX[r][c][k]) are computed with PqDescendants (the
##  number of descendants and the rank and p-class of each are checked
##  against the metadata), and Stage 1a (FS38_Cheap) is applied to each.
##  outfile gets the lines of FS39_RunStage1a (index;result;...;ms), indices
##  already in outfile are skipped (so an interrupted unit is resumed), and
##  codesfile gets index;order of the parent;number of the parent;age;code
##  for the groups which survive.  The index of a group is its position in
##  the family (the parents in the order of GRPS39, the descendants of a
##  parent in the order of PqDescendants), as in the family files.
##
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../order39/scripts/stage1a.g" ) );
LoadPackage( "anupq", false );
Read( FS39_Path( "data/grps39_class_matrix.g" ) );

FS39_UnitDescCache := rec( key := fail, desc := fail );
# The descendants of a parent, by age: the groups from PqDescendants, or, for a parent whose descendants are stored
# (data/descendants/<order>_<id>.txt.gz, lines age;code, written by scripts/gen_descendants_stream.g for the parents
# with too many descendants to hold in memory, 1 December 2026), their codes; FS39_DescCode gives the code either way.
FS39_DescCode := function( g ) if IsInt( g ) then return g; fi; return CodePcGroup( g ); end;
FS39_ParentDescendants := function( x )
    local key, P, desc, f, line, w;
    key := Concatenation( String( x[1] ), "_", String( x[2] ) );
    if FS39_UnitDescCache.key = key then return FS39_UnitDescCache.desc; fi;
    FS39_UnitDescCache.desc := fail;
    f := FS39_Path( "data/descendants/", String( x[1] ), "_", String( x[2] ), ".txt.gz" );
    if IsReadableFile( f ) then
        desc := [];
        for line in SplitString( StringFile( f ), "\n" ) do
            if Length( line ) = 0 or StartsWith( line, "DONE" ) then continue; fi;
            w := SplitString( line, ";" );
            desc[ Int( w[1] ) ] := Int( w[2] );
        od;
        if not IsDenseList( desc ) then Error( "FS39_ParentDescendants: ", f, " has gaps" ); fi;
    else
        P := SmallGroup( x[1], x[2] );
        desc := PqDescendants( P : StepSize := 9 - LogInt( x[1], 3 ) );
    fi;
    if Length( desc ) <> x[3] then
        Error( "FS39_ParentDescendants: ", x[1], "#", x[2], " has ", Length( desc ), " descendants of order 3^9, expected ", x[3] );
    fi;
    FS39_UnitDescCache.key := key; FS39_UnitDescCache.desc := desc;
    return desc;
end;

FS39_RunUnit := function( r, c, segs, outfile, codesfile )
    local plist, offsets, k, done, line, w, seg, x, desc, age, idx, G, code, S, t, res, old, ok;
    plist := GRPS39_CLASS_MATRIX[r][c];
    offsets := [ 0 ];
    for k in [ 1 .. Length( plist ) ] do offsets[k + 1] := offsets[k] + plist[k][3]; od;
    done := [];
    if IsReadableFile( outfile ) then
        for line in SplitString( StringFile( outfile ), "\n" ) do
            w := SplitString( line, ";" );
            if Length( w ) > 1 and Int( w[1] ) <> fail then AddSet( done, Int( w[1] ) ); fi;
        od;
    fi;
    old := BreakOnError; BreakOnError := false;
    for seg in segs do
        k := seg[1];
        x := plist[k];
        if ForAll( [ seg[2] .. seg[3] ], age -> offsets[k] + age in done ) then continue; fi;
        if IsBound( FS39_UnitCurFile ) then PrintTo( FS39_UnitCurFile, "G ", offsets[k] + seg[2], "\n" ); fi;
        desc := FS39_ParentDescendants( x );
        for age in [ seg[2] .. seg[3] ] do
            idx := offsets[k] + age;
            if idx in done then continue; fi;
            if IsBound( FS39_UnitCurFile ) then PrintTo( FS39_UnitCurFile, "S ", idx, "\n" ); fi;
            G := desc[age];
            code := FS39_DescCode( G );
            S := PcGroupCode( code, FS39_ORDER );
            t := Runtime();
            ok := Size( S ) = FS39_ORDER and RankPGroup( S ) = r and PClassPGroup( S ) = c;
            if not ok then
                line := Concatenation( String( idx ), ";error;rank or p-class differs from the metadata" );
            else
                res := CALL_WITH_CATCH( FS38_Cheap, [ S ] );
                if res[1] then
                    line := FS38_Line( idx, res[2] );
                    if res[2].status = "survive" then
                        FS39_AppendLine( codesfile, Concatenation( String( idx ), ";", String( x[1] ), ";", String( x[2] ), ";", String( age ), ";", String( code ) ) );
                    fi;
                else
                    line := Concatenation( String( idx ), ";error;", ReplacedString( String( res[2] ), "\n", " " ) );
                fi;
            fi;
            FS39_AppendLine( outfile, Concatenation( line, ";", String( Runtime() - t ) ) );
        od;
    od;
    BreakOnError := old;
end;
