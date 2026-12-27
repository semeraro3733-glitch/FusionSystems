# Probe 4 of p9 parent 2187#6576 (13 December 2026): the centre condition.  If E (order 3^7) satisfies the
# conditions of the split lemma (notes.md) and is F-essential, then O^{3'}(Out_F(E)) = SL_2(9) acts trivially on
# Z(E) = 3^3 (SL_2(9) has no non-trivial action on GF(3)^3), and Out_S(E) lies in it, so [Z(E), N_S(E)] = 1.  For
# the lines LNS: Stage 1a, the prefilters, then for each candidate of order 3^7 the lemma data and whether
# N_S(E) centralizes Z(E).  The package outcome for the same lines is in probe3_*.out.
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
PORD := 2187; PID := 6576;
Read( FS_Repo( "order39/scripts/stage2.g" ) );
Read( FS39_Path( "validation/c3gen/setup9.g" ) );
if not IsBound( LNS ) then LNS := [ 1 ]; fi;
PB_lines := SplitString( StringFile( FS39_Path( "validation/c3gen/res9x_2187_6576.txt" ) ), "\n" );
PB_Group := function( ln )
    local w, P;
    w := SplitString( PB_lines[ln], " " );
    P := List( [ 1 .. m ], i -> [ IntChar( w[2][2*i-1] ) - 48, IntChar( w[2][2*i] ) - 48 ] ) * one;
    return PcGroupCode( CodePcGroup( MakeS9( P ) ), 3^9 );
end;
PB_Cond := function( S, E )
    local Z, D;
    Z := Centre( E ); D := DerivedSubgroup( E );
    return IsSubset( Z, D ) and Size( D ) = 9 and IsElementaryAbelian( D ) and Index( E, Z ) = 81 and Index( Z, D ) = 3;
end;
for PB_ln in LNS do
    S := PB_Group( PB_ln );
    cheap := FS38_Cheap( S );
    if cheap.status <> "survive" then Print( "# line ", PB_ln, ": Stage 1a ", cheap.status, "\n" ); continue; fi;
    PB_rej := false;
    for PB_f in [ FS39_Pattern32Filter, FS39_E34Filter, FS39_PClass2Filter ] do
        if PB_rej then break; fi;
        pf := PB_f( S, cheap );
        if pf <> fail then
            if pf.status = "reject" then PB_rej := true; else cheap := pf.cheap; fi;
        fi;
    od;
    if PB_rej then Print( "# line ", PB_ln, ": rejected by the prefilters\n" ); continue; fi;
    big := Filtered( cheap.cands, c -> Size( c.E ) = 2187 );
    Print( "# line ", PB_ln, ": candidates ", List( cheap.cands, c -> Size( c.E ) ), "; order 3^7: ",
           List( big, c -> [ IsNormal( S, c.E ), PB_Cond( S, c.E ), Size( Centre( S ) ),
                             IsSubset( Centre( Normalizer( S, c.E ) ), Centre( c.E ) ) ] ),
           " [normal, conditions, |Z(S)|, N_S(E) centralizes Z(E)]\n" );
od;
QUIT;
