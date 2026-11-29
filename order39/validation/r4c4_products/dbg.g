Read( "/home/user/fusionsystems/order39/validation/r4c4_products/ident_products.g" );
label := "r4c4.6981759"; code := 307236173374053286183455568607467609080712945651454982934;
S := PcGroupCode( code, 3^9 );
Read( Concatenation( "/home/user/fusionsystems/order39/data/systems/", label, ".g" ) );
stored := List( FS39_SYSTEMS, r -> FS39_SystemFromData( S, r.data ) );
Print( FSP_DescKey( stored[1] ), "\n" );
Print( FSP_DescKey( stored[7] ), "\n" );
QUIT;
