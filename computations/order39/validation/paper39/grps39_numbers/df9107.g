L := [
[ "S_1", 836805, 311924048997015655871398400216937216 ],
[ "S_27", 836807, 6139601056408259154516734743110310048514 ],
[ "S_27", 836823, 6139601056408259154516734760702496092930 ],
[ "S_31", 10264, 120815078163609238655329050158935504029620992 ],
[ "S_32", 836809, 6139601056408259154516734795886868181762 ] ];
idg := function( x ) if Size( x ) <= 729 then return IdGroup( x ); else return Size( x ); fi; end;
for c in L do
    G := PcGroupCode( c[3], 3^9 );
    Print( "#DF ", c[1], " position ", c[2], " ", SortedList( List( DirectFactorsOfGroup( G ), idg ) ), "\n" );
od;
Print( "#DONE\n" );
QUIT;
