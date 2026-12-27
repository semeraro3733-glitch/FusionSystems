## Number of Borel subgroups (Aut(S)-classes of subgroups Inn(S)K, K a
## 3'-subgroup) and |Aut(S)| for the 16 groups of order 3^8 which support a
## fusion system with O_3(F) = 1 = O^3(F); for the summary table of the paper.
## Output: data/borel_counts.txt, lines "id;|Aut(S)|;Borel subgroups;ms".
if not IsBound( FS_Repo ) then FS_Repo := f -> Filename( DirectoriesPackageLibrary( "FusionSystems", "" )[1], Concatenation( "../../../computations/", f ) ); fi;  # a file of the repository
LoadPackage( "sglppow", false );; LoadPackage( "FusionSystems" );;
ids := [ 2221, 2223, 2224, 2225, 2226, 528387, 528389, 528391, 528436, 528438,
         528472, 704128, 704148, 704154, 798624, 1387745 ];;
out := FS_Repo( "order38/data/borel_counts.txt" );;
PrintTo( out, "" );
for id in ids do
    S := SmallGroup( 6561, id );
    t := Runtime();
    B := BorelSubgroups( S );
    AppendTo( out, id, ";", Size( AutomorphismGroup( S ) ), ";", Length( B ), ";", Runtime() - t, "\n" );
od;
QUIT;
