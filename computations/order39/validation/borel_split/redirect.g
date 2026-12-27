# (Not needed any more: since the reorganisation of the repository in December 2026 the programs contain no absolute paths.  Kept as a record.)
# redirect.g (15 December 2026, 00:20 UTC).  Read FIRST, before validation/borel_split/run_part.g (or
# scripts/stage2.g), when the path /home/user/FusionSystems/ does not lead to the checkout GAP runs in (for example
# a git worktree on a helper machine, where that path is another clone at another commit).
#
# The order38 scripts read their own files and the order38 data through the absolute prefix
# /home/user/FusionSystems/ (on the Stage 2 path: order38/scripts/stage2_ckpt.g, stage2.g, reduce.g,
# known_groups.g and layer_closures.g read stage2.g, reduce.g, known_groups.g, layer_closures.g,
# cyclic_closures.g, the GL tables data/gl*_table.g, data/gl56_a6_extra.g, data/fingerprints.g and
# data/d4_sylow_model.g).  Where that prefix leads to another clone, a run takes those files from it, not from the
# checkout: on 15 December a helper's worktree at the published commit read an older reduce.g that way (without
# the A6 rows of the GL_5(3)/GL_6(3) tables, notes of validation/gl_a6).
#
# This file replaces the global functions Read, ReadAsFunction, InputTextFile, IsExistingFile and IsReadableFile
# by versions that rewrite that prefix to the root of the checkout, the parent of the directory GAP is started in
# (it must be the order39 directory of the checkout: GAPInfo.SystemEnvironment.PWD ends with /order39, and
# ../order38/scripts/stage2.g and ../order39/scripts/stage2.g exist).  Every rewritten path is recorded in
# FS39_REDIRECT_LOG; FS39_RedirectReport() prints them and whether the A6 rows of the tables are loaded.  Paths
# without the prefix are passed on unchanged, so nothing else changes.  Where the prefix already leads to the
# checkout (as on the main machine), the rewritten paths name the same files.
#
#   run (in <checkout>/order39, stdin from /dev/null):
#   gap -q -b -o 8g -l ";<checkout>/gap" validation/borel_split/redirect.g validation/borel_split/run_part.g \
#       -c 'FS39_RedirectReport(); FS39_PartRun( "p9", 34830, CODE, [ ... ], "x1", DIR ); QUIT;'
if not IsBound( FS39_REDIRECT_ORIG ) then
    FS39_REDIRECT_FROM := "/home/user/FusionSystems/";
    FS39_REDIRECT_LOG := [];
    FS39_REDIRECT_TO := function()
        local pwd, n, root;
        if not IsBound( GAPInfo.SystemEnvironment.PWD ) then
            Error( "redirect.g: the environment variable PWD is not set" );
        fi;
        pwd := ShallowCopy( GAPInfo.SystemEnvironment.PWD );
        while Length( pwd ) > 1 and pwd[ Length( pwd ) ] = '/' do Remove( pwd ); od;
        n := Length( pwd );
        if n < 8 or pwd{[ n - 7 .. n ]} <> "/order39" then
            Error( "redirect.g: GAP must be started in the order39 directory of the checkout (PWD = ", pwd, ")" );
        fi;
        root := pwd{[ 1 .. n - 7 ]};
        if not IsExistingFile( Concatenation( root, "order38/scripts/stage2.g" ) )
           or not IsExistingFile( Concatenation( root, "order39/scripts/stage2.g" ) )
           or not IsExistingFile( "scripts/stage2.g" ) then
            Error( "redirect.g: ", root, " is not the root of a checkout with order38 and order39" );
        fi;
        return root;
    end();
    FS39_RedirectPath := function( name )
        local n;
        if IsString( name ) then
            n := Length( FS39_REDIRECT_FROM );
            if Length( name ) > n and name{[ 1 .. n ]} = FS39_REDIRECT_FROM then
                name := Concatenation( FS39_REDIRECT_TO, name{[ n + 1 .. Length( name ) ]} );
                Add( FS39_REDIRECT_LOG, name );
            fi;
        fi;
        return name;
    end;
    FS39_REDIRECT_ORIG := rec( Read := Read, ReadAsFunction := ReadAsFunction, InputTextFile := InputTextFile,
                               IsExistingFile := IsExistingFile, IsReadableFile := IsReadableFile );
    MakeReadWriteGlobal( "Read" );
    Read := function( name ) FS39_REDIRECT_ORIG.Read( FS39_RedirectPath( name ) ); end;
    MakeReadOnlyGlobal( "Read" );
    MakeReadWriteGlobal( "ReadAsFunction" );
    ReadAsFunction := function( name ) return FS39_REDIRECT_ORIG.ReadAsFunction( FS39_RedirectPath( name ) ); end;
    MakeReadOnlyGlobal( "ReadAsFunction" );
    MakeReadWriteGlobal( "InputTextFile" );
    InputTextFile := function( name ) return FS39_REDIRECT_ORIG.InputTextFile( FS39_RedirectPath( name ) ); end;
    MakeReadOnlyGlobal( "InputTextFile" );
    MakeReadWriteGlobal( "IsExistingFile" );
    IsExistingFile := function( name ) return FS39_REDIRECT_ORIG.IsExistingFile( FS39_RedirectPath( name ) ); end;
    MakeReadOnlyGlobal( "IsExistingFile" );
    MakeReadWriteGlobal( "IsReadableFile" );
    IsReadableFile := function( name ) return FS39_REDIRECT_ORIG.IsReadableFile( FS39_RedirectPath( name ) ); end;
    MakeReadOnlyGlobal( "IsReadableFile" );
    Print( "#REDIRECT ", FS39_REDIRECT_FROM, " -> ", FS39_REDIRECT_TO, "\n" );
fi;

FS39_RedirectReport := function()
    local f;
    Print( "#REDIRECT ", Length( FS39_REDIRECT_LOG ), " paths rewritten to ", FS39_REDIRECT_TO, "\n" );
    for f in Set( FS39_REDIRECT_LOG ) do Print( "#REDIRECT   ", f, "\n" ); od;
    if IsBound( FS38_A6ExtraRows ) then
        Print( "#REDIRECT A6 rows of the GL tables: n = 5 ", function() if IsBound( FS38_A6ExtraRows[5] ) then return FS38_A6ExtraRows[5]; else return "none"; fi; end(),
               ", n = 6 ", function() if IsBound( FS38_A6ExtraRows[6] ) then return FS38_A6ExtraRows[6]; else return "none"; fi; end(), "\n" );
    else
        Print( "#REDIRECT FS38_A6ExtraRows is not bound: order38/scripts/reduce.g WITHOUT the A6 rows\n" );
    fi;
end;
