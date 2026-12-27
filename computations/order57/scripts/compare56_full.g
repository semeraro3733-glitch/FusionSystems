#############################################################################
##
##  compare56_full.g   The comparison of the fusion systems on the groups of
##                     order 5^n, n = 3, ..., 6, with the reference systems
##                     of Parker and Semeraro (validation/ps/All5to6.g and
##                     ../order76/validation/ps/All5to{3,4,5}.g), group by
##                     group.
##
##  FS76_ComparePSSignatures (compare_ps.g) identifies the group of a
##  reference system by invariants (known_groups.g); for the maximal class
##  groups SmallGroup(5^6,i), i in {632,633,634} and {640,641,642}, these do
##  not separate the groups (nor do the maximal subgroups and |Aut(S)|), and
##  it uses the reduced signatures for all groups as soon as the order of the
##  automizer of one non-abelian essential subgroup of one reference system
##  is not determined.  Here the group of every reference system is
##  identified, by an isomorphism test where the invariants leave several
##  candidates, and for every group the full signatures
##      [ |Out_F(S)|, sorted list of [ |E|, |Out_F(E)| ] ]
##  are compared when they are known for all its reference systems, the
##  reduced ones ( |Out_F(E)| replaced by 0 for E not elementary abelian)
##  otherwise.
##
##  usage: gap -q -b -o 4g -l ";<repo>/gap" [-c 'FS57C_N := 5;'] scripts/compare56_full.g < /dev/null
##  output: validation/5_<n>/compare_ps_full.txt  (default n = 6)
##
if not IsBound( FS57C_N ) then FS57C_N := 6; fi;
FS76_P := 5; FS76_N := FS57C_N;
Read( Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], "../../../computations/order57/scripts/common.g" ) );
FS76_DIR := Concatenation( FS76_REPO, "/order57/validation/5_", String( FS57C_N ) );
Read( Concatenation( FS76_REPO, "/order57/scripts/compare_ps.g" ) );
if FS57C_N = 6 then
    Read( Concatenation( FS76_REPO, "/order57/validation/ps/All5to6.g" ) );
else
    Read( Concatenation( FS76_REPO, "/order76/validation/ps/All5to", String( FS57C_N ), ".g" ) );
fi;

FS57C_OUT := Concatenation( FS76_DIR, "/compare_ps_full.txt" );
PrintTo( FS57C_OUT, "" );
FS57C_Log := function( arg )
    local out;
    out := OutputTextFile( FS57C_OUT, true ); SetPrintFormattingStatus( out, false );
    CallFuncList( PrintTo, Concatenation( [ out ], arg ) ); CloseStream( out );
    CallFuncList( Print, arg );
end;

# the groups with systems of the pipeline (data/stage2.txt); those with reference systems are added below
FS57C_IDS := List( Filtered( SplitString( ReplacedString( StringFile( FS76_Path( "data/stage2.txt" ) ), "\\\n", "" ), "\n" ),
                             l -> Length( l ) > 0 and l[1] <> '#' and Int( SplitString( l, ";" )[2] ) > 0 ), l -> Int( SplitString( l, ";" )[1] ) );
FS57C_Cache := rec();
FS57C_Identify := function( r, S )
    local key, id, cands, isos;
    key := String( r.code );
    if IsBound( FS57C_Cache.( key ) ) then return FS57C_Cache.( key ); fi;
    id := FS76_PSLibraryNumber( r, S );
    if id = fail then
        cands := FS76_LibraryNumbers( S );
        isos := Filtered( cands, i -> IsomorphismGroups( S, SmallGroup( Size( S ), i ) ) <> fail );
        if Length( isos ) = 1 then id := isos[1]; fi;
        FS57C_Log( "    (group identified by isomorphism tests among the candidates ", cands, ": ", isos, ")\n" );
    fi;
    FS57C_Cache.( key ) := id;
    return id;
end;

L := ValueGlobal( Concatenation( "PS_5to", String( FS57C_N ) ) );
ref := rec(); nofull := [];
for k in [ 1 .. Length( L ) ] do
    x := FS76_PSSignature( L[k] );
    id := FS57C_Identify( L[k], x.S );
    if id = fail then FS57C_Log( "reference system ", k, ": the group is not identified\n" ); continue; fi;
    if not IsBound( ref.( id ) ) then ref.( id ) := rec( full := [], red := [], nfull := 0 ); fi;
    Add( ref.( id ).red, x.sig2 );
    if x.sig <> fail then Add( ref.( id ).full, x.sig ); else Add( nofull, k ); ref.( id ).nfull := ref.( id ).nfull + 1; fi;
    FS57C_Log( "reference system ", k, ": group ", id, ", signature ", x.sig, ", reduced ", x.sig2, "\n" );
od;
mineFull := FS76_PipelineSignatures( false );
mineRed := FS76_PipelineSignatures( true );
ok := true; nf := 0; nr := 0;
for id in Set( Concatenation( FS57C_IDS, List( RecNames( ref ), Int ) ) ) do
    if not IsBound( ref.( id ) ) then ref.( id ) := rec( full := [], red := [], nfull := 0 ); fi;
    if IsBound( mineFull.( id ) ) then a := mineFull.( id ); b := mineRed.( id ); else a := []; b := []; fi;
    if ref.( id ).nfull = 0 then
        eq := SortedList( ref.( id ).full ) = SortedList( a ); how := "full"; nf := nf + Length( ref.( id ).full );
    else
        eq := SortedList( ref.( id ).red ) = SortedList( b ); how := "reduced"; nr := nr + Length( ref.( id ).red );
    fi;
    FS57C_Log( "group ", id, ": ", Length( ref.( id ).red ), " reference systems, ", Length( a ), " systems of the pipeline, ", how, " signatures equal: ", eq, "\n" );
    if not eq then ok := false; FS57C_Log( "   reference: ", SortedList( ref.( id ).full ), "\n   pipeline:  ", SortedList( a ), "\n" ); fi;
od;
FS57C_Log( "reference systems whose signature is not determined (an automizer of a non-abelian subgroup): ", nofull, "\n" );
FS57C_Log( "systems compared with full signatures: ", nf, ", with reduced signatures: ", nr, "; all equal: ", ok, "\n" );
QUIT;
