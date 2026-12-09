# variant for the timing test: the point test also in pass 1, inside FS38_ExtraEarlyOrderTest (PT_ORDER = "after":
# after the cheap-chain test; "before": before it)
FS39_PT_EarlyOrig := FS38_ExtraEarlyOrderTest;
FS39_PT_Counts := rec( calls := 0, rejected := 0, ms := 0 );
FS39_PT_Point := function( E, type )
    local t, r;
    if Size( E ) <= 729 then return false; fi;
    t := Runtime();
    FS39_PT_Counts.calls := FS39_PT_Counts.calls + 1;
    r := FS39_LZ_PointTest( E, FrattiniSubgroup( E ), type );
    FS39_PT_Counts.ms := FS39_PT_Counts.ms + Runtime() - t;
    if r then FS39_PT_Counts.rejected := FS39_PT_Counts.rejected + 1; fi;
    return r;
end;
if PT_ORDER = "after" then
    FS38_ExtraEarlyOrderTest := function( E, type )
        if FS39_PT_EarlyOrig <> false and FS39_PT_EarlyOrig( E, type ) then return true; fi;
        return FS39_PT_Point( E, type );
    end;
else
    FS38_ExtraEarlyOrderTest := function( E, type )
        if FS39_PT_Point( E, type ) then return true; fi;
        return FS39_PT_EarlyOrig <> false and FS39_PT_EarlyOrig( E, type );
    end;
fi;
