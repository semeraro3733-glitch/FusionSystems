#############################################################################
##
##  products77.g    The direct products 7^{1+2}_+ x 7^4#i of order 7^7: the assumptions of Theorem 17 of ../../order58/THEORY.md for all candidates for essential subgroups that are left by the tests.
##  usage (in this directory):  gap -q -b -o 3g -l ";../../../gap" -c 'PR_CANDS := [ 343, 3, 2401, 7 ];' products77.g < /dev/null
##  The systems of product type are counted by ../../order58/scripts/products58.g with PR_JOB := "7:3x4".
##
Read( "common.g" ); Read( Concatenation( FS76_REPO, "/order76/scripts/reduce.g" ) ); Read( "tests77.g" ); Read( "../../order58/scripts/natural.g" ); LoadPackage( "autpgrp", false );;
Read( "../../order58/scripts/cands_products.g" ); CallFuncList( PR_Cands, PR_CANDS ); QUIT;
